//! rwl's screen locker (its `lock` feature, src/features/session/lock.rs), and the lock protocol
//! other lockers use (`ext-session-lock-v1`: swaylock, its handlers/session_lock.rs).
//!
//! Native lock (`lock` action, `axrwl msg lock`): the core owns the locked session. Every key
//! goes to the locker (Ctrl+Alt+Fn still switches VT: another VT asks for its own login), no
//! window keeps the keyboard or the pointer, the frame shows only the pointer on black and a
//! bar that grows with the password typed (its length, never its text), and screenshots are
//! refused. Return checks the password with PAM (service `rwl-lock`, as rwl: on NixOS
//! `security.pam.services.rwl-lock = {};`) on a thread: the bar sweeps grey while it runs and
//! flashes red when it is wrong; only a right password unlocks — no key, no command does. The
//! password lives in a buffer reserved once and wiped (zeroize), handed to the thread and wiped
//! there.
//!
//! A locker client (`ext-session-lock-v1`) locks the same way but draws its own surface on each
//! screen, which gets the keyboard and the pointer. The two exclude each other.

use std::sync::mpsc::{Receiver, Sender, channel};
use std::time::{Duration, Instant};

use smithay::backend::renderer::element::solid::SolidColorRenderElement;
use smithay::backend::renderer::element::{Id, Kind};
use smithay::backend::renderer::utils::CommitCounter;
use smithay::input::keyboard::keysyms as xkb;
use smithay::output::Output;
use smithay::reexports::wayland_server::protocol::wl_output::WlOutput;
use smithay::reexports::wayland_server::protocol::wl_surface::WlSurface;
use smithay::utils::{Logical, Physical, Point, Rectangle, SERIAL_COUNTER, Size};
use smithay::wayland::session_lock::{
    LockSurface, SessionLockHandler, SessionLockManagerState, SessionLocker,
};
use zeroize::{Zeroize, Zeroizing};

use crate::Core;

/// The password buffer's size, reserved once: it never grows, so no copy of the text is left in
/// freed memory. Characters beyond it are ignored.
const PASSWORD_CAP: usize = 1024;
/// Characters that fill the bar (it does not tell a longer password's length).
const FILL_CHARS: usize = 24;
/// The red flash of a wrong password.
const FLASH: Duration = Duration::from_millis(600);
/// The grey sweep while PAM checks (about pam_unix's delay on a failure).
const SWEEP_MS: f64 = 2000.0;
const BLUE: [f32; 4] = [0.30, 0.52, 0.90, 1.0];
const NEUTRAL: [f32; 4] = [0.72, 0.72, 0.72, 1.0];
const RED: [f32; 4] = [0.90, 0.16, 0.16, 1.0];
const TRACK: [f32; 4] = [0.14, 0.14, 0.17, 1.0];
/// rwl's PAM service.
const PAM_SERVICE: &str = "rwl-lock";

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
enum Phase {
    Typing,
    Checking,
    Failed,
}

/// The native lock while it is up (`Core::lock`); dropping it wipes the password.
pub struct LockState {
    user: String,
    password: Zeroizing<String>,
    phase: Phase,
    /// bumped on every visible change (the bar's damage)
    generation: usize,
    since: Instant,
    rx: Receiver<bool>,
    tx: Sender<bool>,
    /// headless (the tests, no screen to hide): AXRWL_LOCK_TEST is the password, PAM not asked
    test_password: Option<String>,
}

impl std::fmt::Debug for LockState {
    fn fmt(&self, f: &mut std::fmt::Formatter<'_>) -> std::fmt::Result {
        f.debug_struct("LockState").field("phase", &self.phase).finish_non_exhaustive()
    }
}

impl LockState {
    fn changed(&mut self) {
        self.generation = self.generation.wrapping_add(1);
    }

    fn push(&mut self, c: char) {
        if self.phase != Phase::Checking && self.password.len() + c.len_utf8() <= PASSWORD_CAP {
            self.password.push(c);
            self.changed();
        }
    }

    fn backspace(&mut self) {
        if self.phase != Phase::Checking {
            self.password.pop();
            self.changed();
        }
    }

    fn clear(&mut self) {
        if self.phase != Phase::Checking {
            self.password.zeroize();
            self.changed();
        }
    }

    /// The password handed to a PAM thread (moved out: this state never holds it during the
    /// check; the thread wipes it).
    fn submit(&mut self) {
        if self.phase == Phase::Checking || self.password.is_empty() {
            return;
        }
        self.phase = Phase::Checking;
        self.since = Instant::now();
        self.changed();
        let password = std::mem::replace(&mut self.password, Zeroizing::new(String::with_capacity(PASSWORD_CAP)));
        let (tx, user, test) = (self.tx.clone(), self.user.clone(), self.test_password.clone());
        std::thread::spawn(move || {
            let ok = match test {
                Some(t) => *password == t,
                None => authenticate(&user, &password),
            };
            drop(password);
            let _ = tx.send(ok);
        });
    }
}

/// Fails closed: any PAM error is a wrong password.
fn authenticate(user: &str, password: &str) -> bool {
    match pam::Authenticator::with_password(PAM_SERVICE) {
        Ok(mut auth) => {
            auth.get_handler().set_credentials(user, password);
            auth.authenticate().is_ok()
        }
        Err(e) => {
            eprintln!("axrwl: lock: PAM service {PAM_SERVICE}: {e}");
            false
        }
    }
}

fn current_user() -> String {
    std::env::var("USER").or_else(|_| std::env::var("LOGNAME")).unwrap_or_default()
}

/// The native lock put up (nothing when the session is locked already, by it or a client).
pub fn lock(core: &mut Core) {
    if core.locked {
        return;
    }
    let (tx, rx) = channel();
    core.lock = Some(LockState {
        user: current_user(),
        password: Zeroizing::new(String::with_capacity(PASSWORD_CAP)),
        phase: Phase::Typing,
        generation: 0,
        since: Instant::now(),
        rx,
        tx,
        test_password: if core.headless { std::env::var("AXRWL_LOCK_TEST").ok().filter(|p| !p.is_empty()) } else { None },
    });
    engage(core);
}

/// Both locks: grabs given up, the keyboard taken from every window, the pointer from all but a
/// locker's surface, the overview and the bar's prompt closed; the hooks told.
fn engage(core: &mut Core) {
    core.locked = true;
    // (a Mod + button grab under way ends: the window manager told, as when the button goes up)
    if core.grabbing {
        core.grabbing = false;
        core.push(10, [0; 4]);
    }
    core.mod_tap = None;
    core.overview = None;
    core.layer_focus = None;
    if let Some(kb) = core.seat.get_keyboard() {
        kb.set_focus(core, None, SERIAL_COUNTER.next_serial());
    }
    core.pointer_under = None;
    core.repoint();
    crate::hooks::lock(core);
}

/// Unlocked: the keyboard back to the window the window manager focused (its enter lists only
/// the keys held now), the pointer to what is under it.
fn disengage(core: &mut Core) {
    core.lock = None;
    core.locked = false;
    core.lock_surfaces.clear();
    if let Some(kb) = core.seat.get_keyboard() {
        let back = core.windows.get(&core.wm_focus_id).and_then(crate::surface_of);
        core.wm_focus = back.clone();
        let serial = SERIAL_COUNTER.next_serial();
        kb.set_focus(core, back, serial);
        // (an X11 window: the X server's input focus on it again)
        if let Some(w) = core.windows.get(&core.wm_focus_id).cloned() {
            crate::x11_input_focus(core, &w, serial);
        }
    }
    core.pointer_under = None;
    core.repoint();
    crate::hooks::unlock(core);
}

/// A key pressed during the native lock (`sym` as typed, `ch` its character).
pub fn key(core: &mut Core, sym: u32, ch: Option<char>) {
    let Some(l) = core.lock.as_mut() else { return };
    match sym {
        xkb::KEY_Return | xkb::KEY_KP_Enter => l.submit(),
        xkb::KEY_Escape => l.clear(),
        xkb::KEY_BackSpace => l.backspace(),
        _ => {
            if let Some(c) = ch.filter(|c| !c.is_control()) {
                l.push(c);
            }
        }
    }
}

/// Each round: PAM's answer (right: unlocked; wrong: the red flash, the buffer emptied), the end
/// of a flash, the sweep moved on.
pub fn tick(core: &mut Core) {
    let Some(l) = core.lock.as_mut() else { return };
    match l.rx.try_recv() {
        Ok(true) => {
            disengage(core);
            return;
        }
        Ok(false) => {
            l.password.zeroize();
            l.phase = Phase::Failed;
            l.since = Instant::now();
            l.changed();
        }
        Err(_) => {}
    }
    match l.phase {
        Phase::Failed if l.since.elapsed() >= FLASH => {
            l.phase = Phase::Typing;
            l.changed();
        }
        Phase::Checking => l.changed(),
        _ => {}
    }
}

fn bar_ids() -> &'static [Id; 2] {
    static IDS: std::sync::OnceLock<[Id; 2]> = std::sync::OnceLock::new();
    IDS.get_or_init(|| [Id::new(), Id::new()])
}

/// rwl's lock bar on a screen of `size`: a dark track 60% of its width, 8 pixels high, centred,
/// and its fill — blue from the middle out with the characters typed, grey sweeping from the
/// left while PAM checks, red when it said no.
pub fn bar(l: &LockState, size: Size<i32, Logical>) -> Vec<SolidColorRenderElement> {
    let (w, h) = (size.w, size.h);
    if w <= 0 || h <= 0 {
        return Vec::new();
    }
    let track_w = (f64::from(w) * 0.6) as i32;
    let height = 8;
    let (x, y) = ((w - track_w) / 2, h / 2 - height / 2);
    let commit = CommitCounter::from(l.generation);
    let rect = |x: i32, w: i32| Rectangle::<i32, Physical>::new(Point::from((x, y)), Size::from((w, height)));
    let track = SolidColorRenderElement::new(bar_ids()[0].clone(), rect(x, track_w), commit, TRACK, Kind::Unspecified);
    let (frac, color, from_left) = match l.phase {
        Phase::Typing => (l.password.chars().count().min(FILL_CHARS) as f64 / FILL_CHARS as f64, BLUE, false),
        Phase::Checking => ((l.since.elapsed().as_secs_f64() * 1000.0 / SWEEP_MS).min(1.0), NEUTRAL, true),
        Phase::Failed => (1.0, RED, false),
    };
    let fill_w = (f64::from(track_w) * frac) as i32;
    if fill_w <= 0 {
        return vec![track];
    }
    let fill_x = if from_left { x } else { x + (track_w - fill_w) / 2 };
    let fill = SolidColorRenderElement::new(bar_ids()[1].clone(), rect(fill_x, fill_w), commit, color, Kind::Unspecified);
    vec![fill, track]
}

/// The locker client's surface for `output`, if it gave one.
pub fn surface_for(core: &Core, output: &Output) -> Option<WlSurface> {
    core.lock_surfaces
        .iter()
        .find(|(s, o)| o == output && s.alive())
        .map(|(s, _)| s.wl_surface().clone())
}

impl SessionLockHandler for Core {
    fn lock_state(&mut self) -> &mut SessionLockManagerState {
        &mut self.session_lock_state
    }

    /// A locker client asks to lock: refused (dropped unconfirmed: the client is told it
    /// failed) while the native lock is up — else a client's unlock could lift it.
    fn lock(&mut self, confirmation: SessionLocker) {
        if self.lock.is_some() {
            return;
        }
        confirmation.lock();
        if !self.locked {
            engage(self);
        }
    }

    fn unlock(&mut self) {
        if self.lock.is_some() {
            return;
        }
        disengage(self);
    }

    /// A locker's surface for a screen: its size, kept to be drawn there; it gets the keyboard.
    fn new_surface(&mut self, surface: LockSurface, output: WlOutput) {
        if self.lock.is_some() {
            return;
        }
        let Some(out) = Output::from_resource(&output).or_else(|| self.space.outputs().next().cloned()) else {
            return;
        };
        let size = self.space.output_geometry(&out).map(|g| g.size).unwrap_or_else(|| (1920, 1080).into());
        surface.with_pending_state(|s| s.size = Some((size.w.max(1) as u32, size.h.max(1) as u32).into()));
        self.lock_surfaces.push((surface.clone(), out));
        if let Some(kb) = self.seat.get_keyboard() {
            kb.set_focus(self, Some(surface.wl_surface().clone()), SERIAL_COUNTER.next_serial());
        }
        self.pointer_under = None;
        self.repoint();
    }
}

// (its globals dispatched through lib.rs's `delegate_dispatch2!`)

/// What a locked screen shows (under the pointer): the native lock's bar on black, or the
/// locker client's surface for it (black until it has one).
pub fn scene(
    renderer: &mut smithay::backend::renderer::gles::GlesRenderer,
    lock: Option<&LockState>,
    surfaces: &[(LockSurface, Output)],
    output: &Output,
    size: Size<i32, Logical>,
) -> Vec<crate::scene::ScreenElement> {
    if let Some(l) = lock {
        return bar(l, size).into_iter().map(crate::scene::ScreenElement::Solid).collect();
    }
    let Some((s, _)) = surfaces.iter().find(|(s, o)| o == output && s.alive()) else { return Vec::new() };
    smithay::backend::renderer::element::surface::render_elements_from_surface_tree(
        renderer,
        s.wl_surface(),
        Point::<i32, Physical>::from((0, 0)),
        1.0,
        1.0,
        Kind::Unspecified,
    )
    .into_iter()
    .map(crate::scene::ScreenElement::Surface)
    .collect()
}

/// The locker client's surfaces told a frame went out on `output`.
pub fn frames(surfaces: &[(LockSurface, Output)], output: &Output, elapsed: Duration) {
    for (s, o) in surfaces {
        if o == output && s.alive() {
            smithay::desktop::utils::send_frames_surface_tree(s.wl_surface(), output, elapsed, None, |_, _| Some(output.clone()));
        }
    }
}
