//! axrwl-core: the Wayland half of axrwl, a window manager whose policy is written in Axion
//! (`../axrwl.axi`). Built on Smithay's `smallvil` (xdg-shell, a seat with keyboard and pointer,
//! shm buffers), it makes NO decision about windows: it reports what happens as events and does
//! what it is told, through a small C interface of integers that Axion's FFI calls directly.
//!
//! The Axion program owns the loop: it calls `axrwl_dispatch` (one round of the Wayland event
//! loop), then drains `axrwl_next_event` / `axrwl_ev`, decides, and issues commands
//! (`axrwl_set_geometry`, `axrwl_focus`, …). Nothing here calls back into Axion.
//!
//! Two modes: winit (a window on the current desktop, rendered with GLES) and headless (no window
//! and no rendering, only the Wayland socket — for automated tests: real clients connect, and the
//! geometry the window manager gave each window is read back with `axrwl_geometry`).
//!
//! Window ids are small positive integers, never reused. Events (`axrwl_next_event`):
//!   1 window opened (id)        2 window closed (id)       3 bound key pressed (binding)
//!   4 output size (w, h)        5 quit requested           6 window clicked (id)
//! Modifier bits for `axrwl_bind_key`: 1 shift, 4 ctrl, 8 alt, 64 logo.
#![allow(clippy::missing_safety_doc)]

use std::cell::RefCell;
use std::collections::{HashMap, VecDeque};
use std::ffi::{CStr, OsString, c_char};
use std::sync::Arc;
use std::time::{Duration, Instant};

use smithay::backend::input::{
    AbsolutePositionEvent, Axis, AxisSource, ButtonState, Event, InputBackend, InputEvent, KeyState,
    KeyboardKeyEvent, PointerAxisEvent, PointerButtonEvent, PointerMotionEvent,
};
use smithay::backend::renderer::damage::OutputDamageTracker;
use smithay::backend::allocator::Fourcc;
use smithay::backend::allocator::dmabuf::Dmabuf;
use smithay::backend::renderer::element::Kind;
use smithay::backend::renderer::element::utils::RescaleRenderElement;
use smithay::backend::renderer::element::memory::MemoryRenderBuffer;
use smithay::input::keyboard::XkbConfig;
use smithay::input::pointer::CursorImageStatus;
use smithay::wayland::dmabuf::{DmabufGlobal, DmabufHandler, DmabufState, ImportNotifier};
use smithay::desktop::{LayerSurface, layer_map_for_output};
use smithay::wayland::cursor_shape::CursorShapeManagerState;
use smithay::wayland::fractional_scale::{FractionalScaleHandler, FractionalScaleManagerState, with_fractional_scale};
use smithay::wayland::selection::primary_selection::{PrimarySelectionHandler, PrimarySelectionState};
use smithay::wayland::text_input::TextInputManagerState;
use smithay::wayland::viewporter::ViewporterState;
use smithay::wayland::xdg_activation::{XdgActivationHandler, XdgActivationState, XdgActivationToken, XdgActivationTokenData};
use smithay::wayland::xdg_toplevel_icon::{XdgToplevelIconHandler, XdgToplevelIconManager};
use smithay::reexports::wayland_server::protocol::wl_output;
use smithay::wayland::shell::wlr_layer::{
    KeyboardInteractivity, Layer as WlrLayer, LayerSurface as WlrLayerSurface, LayerSurfaceData,
    WlrLayerShellHandler, WlrLayerShellState,
};
use smithay::backend::renderer::element::solid::{SolidColorBuffer, SolidColorRenderElement};
use smithay::input::pointer::AxisFrame;
use smithay::backend::renderer::gles::GlesRenderer;
use smithay::backend::renderer::utils::on_commit_buffer_handler;
use smithay::backend::winit::{self, WinitEvent};
use smithay::desktop::{
    PopupKind, PopupManager, Space, Window, WindowSurfaceType, find_popup_root_surface,
    get_popup_toplevel_coords,
};
use smithay::input::keyboard::FilterResult;
use smithay::input::pointer::{ButtonEvent, MotionEvent};
use smithay::input::{Seat, SeatHandler, SeatState};
use smithay::output::{Mode, Output, PhysicalProperties, Subpixel};
use smithay::reexports::calloop::generic::Generic;
use smithay::reexports::calloop::{EventLoop, Interest, LoopSignal, PostAction};
use smithay::reexports::wayland_server::backend::{ClientData, ClientId, DisconnectReason};
use smithay::reexports::wayland_server::protocol::{wl_buffer, wl_seat, wl_surface::WlSurface};
use smithay::reexports::wayland_server::{Client, Display, DisplayHandle, Resource};
use smithay::utils::{Logical, Point, Rectangle, SERIAL_COUNTER, Serial, Transform};
use smithay::reexports::wayland_protocols::xdg::decoration::zv1::server::zxdg_toplevel_decoration_v1::Mode as DecorationMode;
use smithay::wayland::shell::xdg::decoration::{XdgDecorationHandler, XdgDecorationState};
use smithay::wayland::buffer::BufferHandler;
use smithay::wayland::compositor::{
    CompositorClientState, CompositorHandler, CompositorState, get_parent, is_sync_subsurface,
    with_states,
};
use smithay::wayland::output::{OutputHandler, OutputManagerState};
use smithay::wayland::selection::SelectionHandler;
use smithay::wayland::selection::data_device::{
    DataDeviceHandler, DataDeviceState, WaylandDndGrabHandler, set_data_device_focus,
};
use smithay::wayland::shell::xdg::{
    PopupSurface, PositionerState, ToplevelSurface, XdgShellHandler, XdgShellState,
    XdgToplevelSurfaceData,
};
use smithay::wayland::shm::{ShmHandler, ShmState};
use smithay::wayland::socket::ListeningSocketSource;
use smithay::wayland::seat::WaylandFocus;
use smithay::wayland::selection::wlr_data_control::{
    DataControlHandler as WlrDataControlHandler, DataControlState as WlrDataControlState,
};
use smithay::wayland::selection::ext_data_control::{
    DataControlHandler as ExtDataControlHandler, DataControlState as ExtDataControlState,
};
use smithay::wayland::xwayland_shell::{XWaylandShellHandler, XWaylandShellState};
use smithay::reexports::wayland_protocols::xdg::shell::server::xdg_toplevel;
use smithay::utils::Size;
use smithay::xwayland::xwm::{Reorder, ResizeEdge as X11ResizeEdge, XwmId};
use smithay::xwayland::{X11Surface, X11Wm, XWayland, XWaylandEvent, XwmHandler};

/// The compositor state Smithay's handlers work on.
pub struct Core {
    start: std::time::Instant,
    socket: OsString,
    dh: DisplayHandle,
    space: Space<Window>,
    signal: LoopSignal,
    compositor_state: CompositorState,
    xdg_shell_state: XdgShellState,
    shm_state: ShmState,
    _output_manager_state: OutputManagerState,
    seat_state: SeatState<Core>,
    data_device_state: DataDeviceState,
    _xdg_decoration_state: XdgDecorationState,
    popups: PopupManager,
    seat: Seat<Core>,
    output: Option<Output>,
    /// window id → window, and the reverse by its surface
    windows: HashMap<i64, Window>,
    next_id: i64,
    /// events for the Axion program: (kind, args)
    events: VecDeque<(i64, [i64; 6])>,
    /// the arguments of the event `axrwl_next_event` returned last
    current: [i64; 6],
    /// key bindings the window manager takes: (mods, keysym) → (app pattern, binding id) in
    /// order: one whose pattern the focused window's app id contains wins, else one without a
    /// pattern; none matching, the key goes to the window (rwl's per-app bindings)
    bindings: HashMap<(u32, u32), Vec<(String, i64)>>,
    /// rwl's mod-tap (a binding with `key = ""`, keysym 0): the modifiers held when the last
    /// one was pressed, and when — armed by the Mod key, cancelled by any other key or a click
    mod_tap: Option<(std::time::Instant, u32)>,
    /// the modifiers held after the last key
    mod_bits: u32,
    /// passthrough: every key goes to the window but the bindings in `passthrough_keys`
    passthrough: bool,
    passthrough_keys: std::collections::HashSet<i64>,
    /// each window's border, as the window manager set it (`axrwl_set_border`)
    borders: HashMap<i64, Border>,
    /// mouse button bindings: (mods, evdev button code) → binding (-1 move grab, -2 resize grab,
    /// else reported as event 11)
    buttons: HashMap<(u32, u32), Vec<(String, i64)>>,
    /// windows reported to the window manager (event 1, at their first commit)
    announced: std::collections::HashSet<i64>,
    /// the window under the pointer when it last moved (0: none), to report entering another
    hovered: i64,
    /// the surface the pointer was last sent to, and its corner (to notice a window appearing
    /// or moving under a pointer that stays still)
    pointer_under: Option<(WlSurface, Point<f64, Logical>)>,
    /// a Mod + button grab in progress: pointer events go to the window manager, not the clients
    grabbing: bool,
    /// started headless (the tests): no bar
    headless: bool,
    /// a bound button pressed: its release is not forwarded either
    swallowed: Option<u32>,
    /// the session on a TTY (`udev.rs`); `None` in a window or headless
    udev: Option<udev::Udev>,
    dmabuf_state: DmabufState,
    /// the pointer's image as the window under it asked (drawn by us on a TTY)
    cursor_status: CursorImageStatus,
    /// the image a client drags with it (drag and drop), drawn at the pointer while it drags
    dnd_icon: Option<WlSurface>,
    /// the cursor theme's images (by cursor name: "default", "text", "pointer", …) and their
    /// hotspots, loaded when first drawn
    cursor_images: HashMap<String, Option<(MemoryRenderBuffer, Point<i32, Logical>)>>,
    /// rwl's `cursor.cursor_timeout`: the pointer is not drawn once it has not moved, clicked or
    /// scrolled for that long (`cursor_active` its last activity), until it does again
    cursor_hidden: bool,
    cursor_active: Instant,
    /// the pointer moved by a warp, not by the user: the window and screen it lands on are not
    /// reported (no focus follows), only noted
    warping: bool,
    /// rwl's wallpapers, and each screen's viewed tags (from the window manager's status)
    wallpapers: wallpaper::Cache,
    mon_tags: HashMap<i64, i64>,
    // protocols clients expect (foot warns without them): middle-click paste, one app focusing
    // another (activation), fractional scale, named cursors, viewporter, window icons, text input
    primary_selection_state: PrimarySelectionState,
    xdg_activation_state: XdgActivationState,
    _fractional_scale_state: FractionalScaleManagerState,
    _cursor_shape_state: CursorShapeManagerState,
    _viewporter_state: ViewporterState,
    _toplevel_icon_state: XdgToplevelIconManager,
    _text_input_state: TextInputManagerState,
    /// the config's keyboard, touchpad, mouse and cursor settings
    input_cfg: config::Input,
    /// each screen's id for the window manager (by output name), the next one to give, and the
    /// screen the pointer was last on
    output_ids: HashMap<String, i64>,
    /// the last place of each screen sent to the window manager (event 4)
    reported: HashMap<i64, [i64; 6]>,
    layer_shell_state: WlrLayerShellState,
    /// a layer surface (the bar's prompt) holding the keyboard, and the window the window
    /// manager focused meanwhile (it gets it back)
    layer_focus: Option<WlSurface>,
    wm_focus: Option<WlSurface>,
    /// rwl's picture-in-picture and overview (`scene.rs`), and the windows the window manager
    /// gave for the next overview
    pip: Option<scene::Pip>,
    overview: Option<scene::Overview>,
    /// an overview closing: drawn (zooming back) until its animation ends; it takes no input
    overview_closing: Option<scene::Overview>,
    overview_next: Vec<scene::CellSpec>,
    /// rwl's bar: its status pipe, and the last status of each screen written to it
    bar_out: Option<std::io::PipeWriter>,
    bar_status: HashMap<i64, String>,
    next_output: i64,
    pointer_output: i64,
    quit: bool,
    /// clipboard managers and `wl-copy` (without these, wl-copy maps a window of its own to get
    /// the keyboard, and the focus moves when it closes)
    _wlr_data_control_state: WlrDataControlState,
    _ext_data_control_state: ExtDataControlState,
    /// how each window was last placed (`axrwl_place`: 0 tiled, 1 floating at a set size, 2
    /// floating at its own size, centred in `centred`'s rectangle, 3 fullscreen)
    modes: HashMap<i64, i64>,
    centred: HashMap<i64, Rectangle<i32, Logical>>,
    /// the window the window manager focused last (it gets the keyboard once its surface exists:
    /// an X11 window's is associated a moment after it maps)
    wm_focus_id: i64,
    /// XWayland (rwl's): its shell global, its window manager, its display, and the
    /// override-redirect windows (menus, tooltips) shown as the X client places them
    xwayland_shell_state: XWaylandShellState,
    xwm: Option<X11Wm>,
    xdisplay: Option<u32>,
    x11_or: Vec<Window>,
    /// screenshots (rwl's wlr screencopy): copies waiting for their screen's next frame
    pending_screencopy_frames: Vec<screencopy::PendingFrame>,
    /// rwl's effects: fades, tag slides, the startup zoom (`effects.rs`)
    fx: effects::Fx,
    /// rwl's command socket (`rwl msg`, `ipc.rs`)
    ipc: ipc::Server,
    /// rwl's screen locker (`lock.rs`): its state while up; the session locked (by it or a
    /// locker client), the client's surfaces and their screens
    lock: Option<lock::LockState>,
    locked: bool,
    lock_surfaces: Vec<(smithay::wayland::session_lock::LockSurface, Output)>,
    session_lock_state: smithay::wayland::session_lock::SessionLockManagerState,
    /// wlr gamma control (`gamma.rs`): each screen's client, and the ramps it set
    gamma: HashMap<Output, smithay::reexports::wayland_protocols_wlr::gamma_control::v1::server::zwlr_gamma_control_v1::ZwlrGammaControlV1>,
    gamma_ramps: HashMap<Output, Vec<u16>>,
    /// rwl's Lua hooks: what they saw last (`hooks.rs`)
    hooks: hooks::Seen,
    /// rwl's startup_cmds were run (they run once)
    started_cmds: bool,
    /// rwl's render gate: since when each screen (by name) has held its last frame
    gate_since: HashMap<String, std::time::Instant>,
    /// wp-fifo, and when its barriers were last released
    _fifo_state: smithay::wayland::fifo::FifoManagerState,
    last_fifo: Option<std::time::Instant>,
    /// AXRWL_FRAMELOG (headless): the last simulated frame, and what it showed
    last_frame: Option<std::time::Instant>,
    frame_line: Option<String>,
}

/// A window's surface (an X11 window has one once XWayland associates it).
fn surface_of(w: &Window) -> Option<WlSurface> {
    w.wl_surface().map(|s| s.into_owned())
}

/// A window's app id and title (an X11 window's WM_CLASS class and WM_NAME).
pub(crate) fn app_and_title(w: &Window) -> (String, String) {
    if let Some(t) = w.toplevel() {
        return with_states(t.wl_surface(), |st| {
            st.data_map
                .get::<XdgToplevelSurfaceData>()
                .and_then(|d| d.lock().ok().map(|d| (d.app_id.clone().unwrap_or_default(), d.title.clone().unwrap_or_default())))
                .unwrap_or_default()
        });
    }
    w.x11_surface().map(|x| (x.class(), x.title())).unwrap_or_default()
}

/// The size a window's frame (border, rounded clip) goes around: the size the layout asked of
/// a tiled or fullscreen window (its buffer can lag during a resize), else the one the window
/// has — a floating window chooses (a terminal rounds to whole cells).
pub(crate) fn frame_size(w: &Window) -> Size<i32, Logical> {
    if let Some(t) = w.toplevel() {
        let asked = t.with_pending_state(|s| {
            s.size.filter(|_| {
                s.states.contains(xdg_toplevel::State::TiledLeft) || s.states.contains(xdg_toplevel::State::Fullscreen)
            })
        });
        if let Some(sz) = asked {
            return sz;
        }
    }
    w.geometry().size
}

/// Whether a new window asks to float (rwl's): a dialog (a toplevel with a parent; an X11
/// transient or dialog, utility, splash, … window) or one of a fixed size.
fn wants_float(w: &Window) -> bool {
    if let Some(t) = w.toplevel() {
        if t.parent().is_some() {
            return true;
        }
        return with_states(t.wl_surface(), |st| {
            let mut c = st.cached_state.get::<smithay::wayland::shell::xdg::SurfaceCachedState>();
            let s = c.current();
            s.min_size.w > 0 && s.min_size == s.max_size
        });
    }
    if let Some(x) = w.x11_surface() {
        use smithay::xwayland::xwm::WmWindowType as T;
        if x.is_transient_for().is_some() {
            return true;
        }
        if matches!(
            x.window_type(),
            Some(T::Dialog | T::Utility | T::Toolbar | T::Splash | T::Menu | T::DropdownMenu | T::PopupMenu | T::Tooltip | T::Notification)
        ) {
            return true;
        }
        return matches!((x.min_size(), x.max_size()), (Some(a), Some(b)) if a == b && a.w > 0);
    }
    false
}

/// A window's border: `width` pixels around it, outside its geometry, in `color` (straight
/// RGBA, as rwl); four solid-colour buffers, one per side, kept so unchanged sides are not redrawn.
struct Border {
    width: i32,
    color: [f32; 4],
    sides: [SolidColorBuffer; 4],
    /// as a rounded ring (with rounded corners): its element id
    ring: smithay::backend::renderer::element::Id,
}

/// The borders as rwl's rounded rings (rounded corners in use), on the screen whose corner is
/// `origin`: around each window's asked-for size, its radius the corner radius plus the border.
pub(crate) fn border_rings(
    borders: &HashMap<i64, Border>,
    windows: &HashMap<i64, Window>,
    space: &Space<Window>,
    renderer: &mut GlesRenderer,
    round: scene::Round<'_>,
    origin: Point<i32, Logical>,
    fx: &effects::Fx,
) -> Vec<scene::ScreenElement> {
    use smithay::backend::renderer::element::memory::MemoryRenderBufferRenderElement;
    let Some(program) = round.shaders.border_shader.clone() else { return Vec::new() };
    let r = round.radius as f32;
    let mut out = Vec::new();
    for (id, b) in borders {
        if b.width <= 0 {
            continue;
        }
        let Some(w) = windows.get(id) else { continue };
        let Some(loc) = space.element_location(w) else { continue };
        let (alpha, dx) = fx.of(*id);
        let loc = loc - origin + Point::from((dx, 0));
        let size = frame_size(w);
        let bw = b.width;
        let mut color = b.color;
        color[3] *= alpha;
        let outer: Rectangle<i32, Logical> =
            Rectangle::new((loc.x - bw, loc.y - bw).into(), (size.w + 2 * bw, size.h + 2 * bw).into());
        let Ok(inner) = MemoryRenderBufferRenderElement::from_buffer(
            renderer,
            (f64::from(outer.loc.x), f64::from(outer.loc.y)),
            &round.shaders.dummy_border_buffer,
            None,
            None,
            Some(outer.size),
            Kind::Unspecified,
        ) else {
            continue;
        };
        out.push(scene::ScreenElement::RoundedBorder(rounded::RoundedBorderElem {
            id: b.ring.clone(),
            commit: smithay::backend::renderer::utils::CommitCounter::default(),
            inner,
            outer_x: outer.loc.x as f32,
            outer_y: outer.loc.y as f32,
            outer_w: outer.size.w as f32,
            outer_h: outer.size.h as f32,
            bw: bw as f32,
            radius_outer: r + bw as f32,
            radius_inner: r,
            color,
            program: program.clone(),
        }));
    }
    out
}

mod udev;
mod bar;
mod hintfont;
mod scene;
mod wallpaper;
mod effects;
mod ipc;
mod lock;
mod gamma;
mod hooks;
mod rounded;
mod screencopy;

/// Frame callbacks to `output`'s layer surfaces (the bar), after a frame.
/// Now on CLOCK_MONOTONIC, the clock libinput stamps its events with: every time a client is
/// sent (input events made up here — a warp, a re-point, a typed key — and frame callbacks)
/// counts from the same origin as the real input events. They used to count from axrwl's start,
/// so a made-up pointer motion went hours back in time between two libinput ones, which
/// Chromium (Electron apps: Signal) reads as the pointer's own history.
pub(crate) fn monotonic() -> Duration {
    smithay::utils::Clock::<smithay::utils::Monotonic>::new().now().into()
}

/// [`monotonic`] in milliseconds, as input events carry it (wrapping, as libinput's does).
pub(crate) fn input_time() -> u32 {
    monotonic().as_millis() as u32
}

/// Every surface on `output` told a frame went out (also when a frame is held: a client waiting
/// for one before drawing its resize would wait for ever).
pub(crate) fn frame_callbacks(core: &Core, output: &Output) {
    let elapsed = monotonic();
    core.space.elements().for_each(|w| {
        w.send_frame(output, elapsed, Some(Duration::ZERO), |_, _| Some(output.clone()));
    });
    if let CursorImageStatus::Surface(s) = &core.cursor_status {
        smithay::desktop::utils::send_frames_surface_tree(s, output, elapsed, None, |_, _| Some(output.clone()));
    }
    if let Some(s) = &core.dnd_icon {
        smithay::desktop::utils::send_frames_surface_tree(s, output, elapsed, None, |_, _| Some(output.clone()));
    }
    layer_frames(output, elapsed);
    lock::frames(&core.lock_surfaces, output, elapsed);
}

pub(crate) fn layer_frames(output: &Output, elapsed: Duration) {
    let map = layer_map_for_output(output);
    for l in map.layers() {
        l.send_frame(output, elapsed, Some(Duration::ZERO), |_, _| Some(output.clone()));
    }
}

/// A key while the overview is open (`Intercept(OV_KEY - keysym)`), or one it swallows.
const OV_KEY: i64 = -(1 << 40);
const OV_SWALLOW: i64 = OV_KEY + 1;

/// (rwl's `actions::spawn_reparented`, which the bar calls too.)
pub(crate) mod actions {
    /// Spawns a child that never becomes a zombie of the compositor: it forks once more and
    /// exits at once, reparenting the program to init, which reaps it (as rwl).
    #[allow(unsafe_code)]
    pub(crate) fn spawn_reparented(command: &mut std::process::Command) -> std::io::Result<()> {
        use std::os::unix::process::CommandExt as _;
        // SAFETY: the closure runs in the forked child before exec and calls only the
        // async-signal-safe `fork` / `_exit`
        unsafe {
            command.pre_exec(|| match libc::fork() {
                -1 => Err(std::io::Error::last_os_error()),
                0 => Ok(()),
                _ => libc::_exit(0),
            });
        }
        let mut child = command.spawn()?;
        let _ = child.wait();
        Ok(())
    }
}

thread_local! {
    static CORE: RefCell<Option<(EventLoop<'static, Core>, Core)>> = const { RefCell::new(None) };
}

impl Core {
    /// Keeps a popup (a right-click menu, a dropdown) on its screen: the positioner's own rules
    /// (flip to the other side, slide, resize — what the client allowed) applied against the
    /// screen the popup's window or layer surface is on. Without it a menu opened near the right
    /// edge was placed past it, out of sight.
    fn unconstrain_popup(&self, popup: &PopupSurface) {
        let kind = PopupKind::Xdg(popup.clone());
        let Ok(root) = find_popup_root_surface(&kind) else {
            return;
        };
        // the popup's position is relative to its parent, whose origin is the root's (window
        // geometry or layer surface) plus the parent popups' offsets
        let (screen, root_loc) = if let Some(w) = self
            .windows
            .values()
            .find(|w| w.wl_surface().is_some_and(|s| *s == root))
        {
            let Some(geo) = self.space.element_geometry(w) else {
                return;
            };
            let Some(screen) = self
                .space
                .outputs_for_element(w)
                .into_iter()
                .filter_map(|o| self.space.output_geometry(&o))
                .reduce(|a, b| a.merge(b))
            else {
                return;
            };
            (screen, geo.loc)
        } else {
            let found = self.space.outputs().find_map(|o| {
                let map = layer_map_for_output(o);
                let layer = map.layer_for_surface(&root, WindowSurfaceType::TOPLEVEL)?;
                let at = map.layer_geometry(layer)?.loc;
                let out = self.space.output_geometry(o)?;
                Some((out, out.loc + at))
            });
            let Some(found) = found else {
                return;
            };
            found
        };
        let mut target = screen;
        target.loc -= get_popup_toplevel_coords(&kind);
        target.loc -= root_loc;
        popup.with_pending_state(|state| {
            state.geometry = state.positioner.get_unconstrained_geometry(target);
        });
    }

    fn id_of(&self, surface: &WlSurface) -> Option<i64> {
        self.windows
            .iter()
            .find(|(_, w)| w.wl_surface().is_some_and(|s| *s == *surface))
            .map(|(id, _)| *id)
    }

    fn id_of_x11(&self, x: &X11Surface) -> Option<i64> {
        self.windows
            .iter()
            .find(|(_, w)| w.x11_surface() == Some(x))
            .map(|(id, _)| *id)
    }

    /// A window gone (its toplevel destroyed, its X11 window unmapped): forgotten, and the
    /// window manager told (event 2).
    fn window_gone(&mut self, id: i64) {
        let last = hooks::last_state(self, id);
        ipc::window_closed(self, id);
        if let Some(w) = self.windows.remove(&id) {
            self.space.unmap_elem(&w);
        }
        self.borders.remove(&id);
        self.modes.remove(&id);
        self.centred.remove(&id);
        let was_announced = self.announced.remove(&id);
        self.fx.gone(id);
        if self.pip.as_ref().is_some_and(|p| p.window == id) {
            self.pip = None;
        }
        if let Some(ov) = self.overview.as_mut() {
            ov.cells.retain(|c| c.window != id);
            ov.hovered = None;
            ov.selected = None;
            ov.changed();
        }
        if self.hovered == id {
            self.hovered = 0;
        }
        if self.wm_focus_id == id {
            self.wm_focus_id = 0;
        }
        if was_announced {
            self.push(2, [id, 0, 0, 0]);
            hooks::window_closed(self, id, last);
        }
    }

    /// A floating window at its own size, centred in the rectangle the window manager gave
    /// (again whenever its size changes, until it is placed otherwise).
    fn centre(&mut self, id: i64) {
        let (Some(w), Some(r)) = (self.windows.get(&id).cloned(), self.centred.get(&id).copied()) else { return };
        let size = match w.x11_surface() {
            Some(x) => match (x.min_size(), x.max_size()) {
                (Some(a), Some(b)) if a == b && a.w > 0 => a,
                _ => x.geometry().size,
            },
            None => w.geometry().size,
        };
        let size = if size.w > 0 && size.h > 0 { size } else { Size::from((r.size.w / 2, r.size.h / 2)) };
        // the window and its border stay inside the area (the bar's exclusive zone is not
        // in it): a window wanting more than fits is asked for what fits and kept at the
        // area's corner meanwhile (an Electron window asking near the whole screen sat its
        // border over the bar)
        let bw = self.borders.get(&id).map_or(0, |b| b.width);
        let (room_w, room_h) = ((r.size.w - 2 * bw).max(1), (r.size.h - 2 * bw).max(1));
        if size.w > room_w || size.h > room_h {
            if let Some(t) = w.toplevel() {
                let fit = Size::from((size.w.min(room_w), size.h.min(room_h)));
                t.with_pending_state(|s| s.size = Some(fit));
                if t.is_initial_configure_sent() {
                    t.send_pending_configure();
                }
            }
        }
        let loc = Point::from((
            (r.loc.x + (r.size.w - size.w) / 2).max(r.loc.x + bw),
            (r.loc.y + (r.size.h - size.h) / 2).max(r.loc.y + bw),
        ));
        if self.space.element_location(&w) != Some(loc) {
            self.space.map_element(w.clone(), loc, false);
        }
        if let Some(x) = w.x11_surface() {
            if x.geometry() != Rectangle::new(loc, size) {
                let _ = x.configure(Rectangle::new(loc, size));
            }
        }
    }

    fn push(&mut self, kind: i64, args: [i64; 4]) {
        self.events.push_back((kind, [args[0], args[1], args[2], args[3], 0, 0]));
    }

    fn push6(&mut self, kind: i64, args: [i64; 6]) {
        self.events.push_back((kind, args));
    }

    /// The borders to draw: four rectangles around each mapped window that has one, outside its
    /// geometry (the window manager leaves the room, placing the window `width` pixels in).
    fn border_elements(&mut self, origin: Point<i32, Logical>) -> Vec<SolidColorRenderElement> {
        let mut out = Vec::new();
        for (id, b) in &mut self.borders {
            if b.width <= 0 {
                continue;
            }
            let Some(w) = self.windows.get(id) else {
                continue;
            };
            let Some(loc) = self.space.element_location(w) else {
                continue;
            };
            // (on the screen being drawn, whose corner is `origin` in the space; where the window
            // is drawn, sliding, and as opaque)
            let (alpha, dx) = self.fx.of(*id);
            let loc = loc - origin + Point::from((dx, 0));
            // the size asked of a tiled window (where the border belongs), else the one it has
            let size = frame_size(w);
            let bw = b.width;
            let rects: [((i32, i32), (i32, i32)); 4] = [
                ((loc.x - bw, loc.y - bw), (size.w + 2 * bw, bw)),
                ((loc.x - bw, loc.y + size.h), (size.w + 2 * bw, bw)),
                ((loc.x - bw, loc.y), (bw, size.h)),
                ((loc.x + size.w, loc.y), (bw, size.h)),
            ];
            for (side, (at, sz)) in b.sides.iter_mut().zip(rects) {
                side.update(sz, b.color);
                out.push(SolidColorRenderElement::from_buffer(side, at, 1.0, alpha, Kind::Unspecified));
            }
        }
        out
    }

    /// A key while the overview is open: the window manager decides (event 21: the keysym, the
    /// window under the pointer or 0) — hints, the selection, Return and Escape are its policy.
    fn overview_key(&mut self, sym: u32) {
        let Some(ov) = self.overview.as_ref() else { return };
        let hovered = ov.hovered.and_then(|i| ov.cells.get(i)).map_or(0, |c| c.window);
        self.push(21, [i64::from(sym), hovered, 0, 0]);
    }

    /// The overview closes on window `w`: the window manager is told (event 15), it shows it.
    fn overview_pick(&mut self, w: i64) {
        self.close_overview();
        self.push(15, [w, 0, 0, 0]);
    }

    /// A layer surface wanting the keyboard exclusively (the bar's prompt) takes it; letting go,
    /// the window the window manager focused gets it back.
    fn layer_keyboard(&mut self, layer: &LayerSurface) {
        if self.locked {
            return;
        }
        // (rwl's bar asks OnDemand for its prompt; Exclusive takes it as well)
        let wants = layer.cached_state().keyboard_interactivity != KeyboardInteractivity::None
            && matches!(layer.layer(), WlrLayer::Top | WlrLayer::Overlay);
        let surface = layer.wl_surface().clone();
        let Some(kb) = self.seat.get_keyboard() else { return };
        let serial = SERIAL_COUNTER.next_serial();
        if wants && self.layer_focus.as_ref() != Some(&surface) {
            self.layer_focus = Some(surface.clone());
            kb.set_focus(self, Some(surface), serial);
        } else if !wants && self.layer_focus.as_ref() == Some(&surface) {
            self.layer_focus = None;
            let back = self.wm_focus.clone().filter(Resource::is_alive);
            kb.set_focus(self, back, serial);
        }
    }

    /// The cursor theme's arrow (the config's `cursor.cursor_theme` / `cursor_size`, else
    /// XCURSOR_THEME / XCURSOR_SIZE, else the default theme at 24 pixels), loaded once.
    fn cursor_buffer(&mut self, name: &str) -> Option<(MemoryRenderBuffer, Point<i32, Logical>)> {
        if !self.cursor_images.contains_key(name) {
            let env = |k: &str| std::env::var(k).ok().filter(|v| !v.is_empty());
            let theme = Some(self.input_cfg.cursor_theme.clone())
                .filter(|t| !t.is_empty())
                .or_else(|| env("XCURSOR_THEME"))
                .unwrap_or_else(|| "default".into());
            let size = Some(self.input_cfg.cursor_size)
                .filter(|s| *s > 0)
                .or_else(|| env("XCURSOR_SIZE").and_then(|s| s.parse().ok()))
                .unwrap_or(24);
            // the cursor named (a client's cursor shape), else the theme's arrow, else (no theme
            // found) a plain arrow drawn here, as rwl
            let img = load_cursor(&theme, size, name)
                .or_else(|| load_cursor(&theme, size, "default"))
                .or_else(|| ["Adwaita", "default", "breeze_cursors"].iter().find_map(|t| load_cursor(t, size, "default")))
                .or_else(|| {
                    eprintln!("axrwl: no cursor theme '{theme}' (XCURSOR_PATH?): a plain arrow instead");
                    Some(builtin_arrow())
                });
            self.cursor_images.insert(name.to_string(), img);
        }
        self.cursor_images.get(name).cloned().flatten()
    }

    /// The window manager's id for `output` (given on first sight).
    fn output_id(&mut self, output: &Output) -> i64 {
        let name = output.name();
        if let Some(id) = self.output_ids.get(&name) {
            return *id;
        }
        let id = self.next_output;
        self.next_output += 1;
        self.output_ids.insert(name, id);
        id
    }

    /// The screen the window manager calls `id`.
    fn output_by_id(&self, id: i64) -> Option<Output> {
        let name = self.output_ids.iter().find(|(_, v)| **v == id).map(|(n, _)| n.clone())?;
        self.space.outputs().find(|o| o.name() == name).cloned()
    }

    /// Tells the window manager where `output` is (event 4: id, x, width, height); the screens
    /// are side by side, so y is 0.
    /// (Event 4: id, then the part the windows may use — the screen less what a bar or another
    /// layer surface reserves — x, y, width, height, and the screen's own height.) Sent again
    /// only when it changed.
    fn report_output(&mut self, output: &Output) {
        let Some(geo) = self.space.output_geometry(output) else { return };
        let zone = layer_map_for_output(output).non_exclusive_zone();
        let id = self.output_id(output);
        let area = [
            id,
            i64::from(geo.loc.x + zone.loc.x),
            i64::from(geo.loc.y + zone.loc.y),
            i64::from(zone.size.w),
            i64::from(zone.size.h),
            i64::from(geo.size.h),
        ];
        if self.reported.get(&id) == Some(&area) {
            return;
        }
        self.reported.insert(id, area);
        self.push6(4, area);
    }

    /// Every screen's layer surfaces laid out again (a bar mapped, resized, hidden) and the
    /// window manager told where the windows go now.
    fn layers_changed(&mut self) {
        let outputs: Vec<Output> = self.space.outputs().cloned().collect();
        for o in &outputs {
            layer_map_for_output(o).arrange();
            self.report_output(o);
        }
    }

    /// The pointer moved to `pos` (in the space): during a grab the window manager is told; else
    /// entering another window is reported (it may take the focus) and the window under it gets
    /// the motion.
    fn pointer_to(&mut self, pos: Point<f64, Logical>, time: u32) {
        // locked: the pointer moves, over a locker's surface or nothing; nothing else is told
        if self.locked {
            let under = self.under_or_lock(pos);
            self.pointer_under = under.clone();
            if let Some(pointer) = self.seat.get_pointer() {
                let serial = SERIAL_COUNTER.next_serial();
                pointer.motion(self, under, &MotionEvent { location: pos, serial, time });
                pointer.frame(self);
            }
            return;
        }
        // onto another screen: reported (with sloppy focus it becomes the selected one)
        let under_output = self.space.output_under(pos).next().cloned();
        if let Some(o) = under_output {
            let id = self.output_id(&o);
            if id != self.pointer_output {
                self.pointer_output = id;
                if !self.warping {
                    self.push(14, [id, 0, 0, 0]);
                }
            }
        }
        // the overview: the cell under the pointer is highlighted (nothing else sees the pointer)
        if self.overview.is_some() {
            let out = self.overview.as_ref().map(|o| o.output.clone());
            let origin = out.and_then(|o| self.space.output_geometry(&o)).map(|g| g.loc).unwrap_or_default();
            if let Some(p) = self.seat.get_pointer() {
                p.set_location(pos);
            }
            if let Some(ov) = self.overview.as_mut() {
                let at = (pos.x as i32 - origin.x, pos.y as i32 - origin.y).into();
                let hit = ov.cell_at(at);
                if hit != ov.hovered {
                    ov.hovered = hit;
                    if hit.is_some() {
                        ov.selected = hit;
                    }
                    ov.changed();
                }
            }
            return;
        }
        if self.grabbing {
            self.push(9, [pos.x as i64, pos.y as i64, 0, 0]);
            if let Some(pointer) = self.seat.get_pointer() {
                let serial = SERIAL_COUNTER.next_serial();
                pointer.motion(self, None, &MotionEvent { location: pos, serial, time });
                pointer.frame(self);
            }
            return;
        }
        let at = self.window_at(pos);
        if at != self.hovered {
            self.hovered = at;
            // (a warp is not the user moving the pointer: no focus follows it, as in rwl)
            if at != 0 && !self.warping {
                self.push(7, [at, 0, 0, 0]);
            }
        }
        let under = self.surface_under(pos);
        // over no surface (the wallpaper, a gap): the theme's arrow, not the last window's
        // cursor (it may have hidden it)
        if under.is_none() && !matches!(self.cursor_status, CursorImageStatus::Named(_)) {
            self.cursor_status = CursorImageStatus::default_named();
        }
        self.pointer_under = under.clone();
        if let Some(pointer) = self.seat.get_pointer() {
            let serial = SERIAL_COUNTER.next_serial();
            pointer.motion(self, under, &MotionEvent { location: pos, serial, time });
            pointer.frame(self);
        }
    }

    /// rwl's mod-tap gesture, after each key (`after` the modifiers it left held): pressing Mod
    /// arms it, a modifier pressed while Mod is held joins it (and restarts its 250 ms), any other
    /// key cancels it; letting go of Mod within 250 ms runs the binding of `key = ""` with the
    /// modifiers gathered (`M` a tap of Mod alone, `M..S` Mod held while Shift is tapped).
    fn mod_tap_key(&mut self, pressed: bool, after: u32, app: &str) {
        let modkey = if std::env::var("AXRWL_MOD").is_ok_and(|v| v == "alt") { 8 } else { 64 };
        let before = std::mem::replace(&mut self.mod_bits, after);
        if pressed {
            let newly = after & !before;
            if newly == 0 {
                self.mod_tap = None;
            } else if newly & modkey != 0 {
                self.mod_tap = Some((std::time::Instant::now(), after));
            } else if let Some((_, peak)) = self.mod_tap {
                self.mod_tap = Some((std::time::Instant::now(), peak | after));
            }
        } else if before & modkey != 0 && after & modkey == 0 {
            if let Some((start, peak)) = self.mod_tap.take() {
                if start.elapsed() <= Duration::from_millis(250) {
                    let hit = self.bindings.get(&(peak, 0)).and_then(|l| pick_binding(l, app));
                    if let Some(b) = hit {
                        self.push(3, [b, 0, 0, 0]);
                    }
                }
            }
        }
    }

    /// dwl's motionnotify(0) after a change of layout: a window opened, closed, moved or resized
    /// under a pointer that stays still gets the pointer (scrolling it needs no move first). The
    /// focus is not changed (sloppy focus waits for the pointer to move, as dwl).
    fn refresh_pointer(&mut self) {
        if self.grabbing || self.overview.is_some() {
            return;
        }
        let Some(pointer) = self.seat.get_pointer() else { return };
        let pos = pointer.current_location();
        let under = self.under_or_lock(pos);
        if under == self.pointer_under {
            return;
        }
        if under.is_none() && !matches!(self.cursor_status, CursorImageStatus::Named(_)) {
            self.cursor_status = CursorImageStatus::default_named();
        }
        self.pointer_under = under.clone();
        let serial = SERIAL_COUNTER.next_serial();
        let time = input_time();
        pointer.motion(self, under, &MotionEvent { location: pos, serial, time });
        pointer.frame(self);
    }

    /// The pointer sent again to what is under it (now: a lock came or went).
    fn repoint(&mut self) {
        self.pointer_under = None;
        let (g, o) = (self.grabbing, self.overview.take());
        self.grabbing = false;
        self.refresh_pointer();
        self.grabbing = g;
        self.overview = o;
    }

    /// What the pointer at `pos` is over: while locked, only a locker's surface on that screen
    /// (the native lock: nothing).
    fn under_or_lock(&self, pos: Point<f64, Logical>) -> Option<(WlSurface, Point<f64, Logical>)> {
        if !self.locked {
            return self.surface_under(pos);
        }
        let o = self.space.output_under(pos).next()?;
        let geo = self.space.output_geometry(o)?;
        lock::surface_for(self, o).map(|s| (s, geo.loc.to_f64()))
    }

    /// The modifier bits held now (Shift 1, Ctrl 4, Alt 8, Logo 64).
    fn mods_now(&self) -> u32 {
        self.seat.get_keyboard().map_or(0, |k| {
            let m = k.modifier_state();
            u32::from(m.shift) | (u32::from(m.ctrl) << 2) | (u32::from(m.alt) << 3) | (u32::from(m.logo) << 6)
        })
    }

    /// The config's keyboard (layout, repeat) and pointer devices; the cursor reloaded.
    fn apply_input_config(&mut self) {
        let cfg = self.input_cfg.clone();
        if let Some(kb) = self.seat.get_keyboard() {
            let xkb = XkbConfig {
                rules: &cfg.xkb_rules,
                model: &cfg.xkb_model,
                layout: &cfg.xkb_layout,
                variant: &cfg.xkb_variant,
                options: Some(cfg.xkb_options.clone()).filter(|o| !o.is_empty()),
            };
            if let Err(e) = kb.set_xkb_config(self, xkb) {
                eprintln!("axrwl: keyboard layout '{}': {e:?}", cfg.xkb_layout);
            }
            kb.change_repeat_info(cfg.repeat_rate, cfg.repeat_delay);
            // rwl's numlock / capslock: locked as the config says (a new keymap starts unlocked)
            let mut mods = kb.modifier_state();
            mods.num_lock = cfg.numlock;
            mods.caps_lock = cfg.capslock;
            kb.set_modifier_state(mods);
            kb.advertise_modifier_state(self);
            // (set here, not by a key: the lights are not told otherwise)
            let leds = kb.led_state();
            udev::set_leds(self, leds);
        }
        udev::reconfigure_devices(self);
        self.cursor_images.clear();
    }

    /// The app id of the window with the keyboard focus ("" none).
    fn focused_app(&self) -> String {
        let f = self.seat.get_keyboard().and_then(|k| k.current_focus());
        f.and_then(|s| self.id_of(&s))
            .and_then(|id| self.windows.get(&id))
            .map(|w| app_and_title(w).0)
            .unwrap_or_default()
    }

    /// Taps the keys named in `names` (XKB keysym names, whitespace separated) into the window
    /// with the keyboard focus, as if typed (rwl's `keyaction`).
    fn send_keys(&mut self, names: &str) {
        let Some(kb) = self.seat.get_keyboard() else { return };
        for name in names.split_whitespace() {
            let Some(sym) = config::keysym(name) else { continue };
            let code = kb.with_xkb_state(self, |ctx| {
                let xkb = ctx.xkb().lock().ok()?;
                // SAFETY: the keymap is only read here, on the thread that owns the keyboard
                let km = unsafe { xkb.keymap() };
                let mut found = None;
                km.key_for_each(|km, kc| {
                    if found.is_none() && km.key_get_syms_by_level(kc, 0, 0).iter().any(|k| k.raw() == sym) {
                        found = Some(kc);
                    }
                });
                found
            });
            let Some(code) = code else { continue };
            let time = input_time();
            for state in [KeyState::Pressed, KeyState::Released] {
                let serial = SERIAL_COUNTER.next_serial();
                let _ = kb.input::<(), _>(self, code, state, serial, time, |_, _, _| FilterResult::Forward);
            }
        }
    }

    /// The id of the window at `pos` (0: none).
    fn window_at(&self, pos: Point<f64, Logical>) -> i64 {
        let hit = self
            .space
            .element_under(pos)
            .and_then(|(w, _)| surface_of(w));
        hit.and_then(|s| self.id_of(&s)).unwrap_or(0)
    }

    /// The surface under `pos`: a layer surface above the windows (a bar), a window, a layer
    /// surface below them.
    fn surface_under(&self, pos: Point<f64, Logical>) -> Option<(WlSurface, Point<f64, Logical>)> {
        let output = self.space.output_under(pos).next();
        let layer_at = |layer: WlrLayer| -> Option<(WlSurface, Point<f64, Logical>)> {
            let o = output?;
            let geo = self.space.output_geometry(o)?;
            let map = layer_map_for_output(o);
            let l = map.layer_under(layer, pos - geo.loc.to_f64())?;
            let lgeo = map.layer_geometry(l)?;
            let at = lgeo.loc + geo.loc;
            l.surface_under(pos - at.to_f64(), WindowSurfaceType::ALL)
                .map(|(s, p)| (s, (p + at).to_f64()))
        };
        layer_at(WlrLayer::Overlay)
            .or_else(|| layer_at(WlrLayer::Top))
            .or_else(|| {
                self.space.element_under(pos).and_then(|(window, location)| {
                    window
                        .surface_under(pos - location.to_f64(), WindowSurfaceType::ALL)
                        .map(|(s, p)| (s, (p + location).to_f64()))
                })
            })
            .or_else(|| layer_at(WlrLayer::Bottom))
            .or_else(|| layer_at(WlrLayer::Background))
    }

    fn input<I: InputBackend>(&mut self, event: InputEvent<I>) {
        match event {
            InputEvent::Keyboard { event, .. } => {
                let serial = SERIAL_COUNTER.next_serial();
                let time = Event::time_msec(&event);
                let pressed = event.state() == KeyState::Pressed;
                let Some(keyboard) = self.seat.get_keyboard() else {
                    return;
                };
                let bindings = self.bindings.clone();
                let app = self.focused_app();
                let passthrough = self.passthrough;
                let allowed = self.passthrough_keys.clone();
                let overview_open = self.overview.is_some();
                let (locked, native_lock) = (self.locked, self.lock.is_some());
                let mut lock_key: Option<(u32, Option<char>)> = None;
                let mut after = self.mod_bits;
                let hit = keyboard.input::<i64, _>(
                    self,
                    event.key_code(),
                    event.state(),
                    serial,
                    time,
                    |_, mods, handle| {
                        let m = u32::from(mods.shift)
                            | (u32::from(mods.ctrl) << 2)
                            | (u32::from(mods.alt) << 3)
                            | (u32::from(mods.logo) << 6);
                        after = m;
                        // the keysym as typed (Shift+p is P), then the key's own (p), as rwl
                        let modified = handle.modified_sym().raw();
                        let base = handle
                            .raw_latin_sym_or_raw_current_sym()
                            .map_or(modified, |k| k.raw());
                        // Ctrl+Alt+F1…F12 (XF86Switch_VT_1…12): another virtual terminal
                        if (0x1008_FE01..=0x1008_FE0C).contains(&modified) {
                            return if pressed {
                                FilterResult::Intercept(-i64::from(modified - 0x1008_FE00))
                            } else {
                                FilterResult::Forward
                            };
                        }
                        // locked: the native lock takes every key (the password), a locker
                        // client gets them as the keyboard's focus; no binding runs
                        if native_lock {
                            if pressed {
                                lock_key = Some((modified, handle.modified_sym().key_char()));
                            }
                            return FilterResult::Intercept(OV_SWALLOW);
                        }
                        if locked {
                            return FilterResult::Forward;
                        }
                        // (keysym 0 is the mod-tap's, never a key's own)
                        let hit = bindings
                            .get(&(m, modified))
                            .filter(|_| modified != 0)
                            .and_then(|l| pick_binding(l, &app))
                            .or_else(|| bindings.get(&(m, base)).filter(|_| base != 0).and_then(|l| pick_binding(l, &app)));
                        // the overview takes the keys: arrows always, then a binding (Mod+key
                        // closes it), then any other key (a hint, Return, Escape, BackSpace)
                        if overview_open {
                            let arrow = (0xff51..=0xff54).contains(&modified);
                            return match hit {
                                _ if !pressed => FilterResult::Intercept(OV_SWALLOW),
                                Some(b) if !arrow => FilterResult::Intercept(b),
                                _ => FilterResult::Intercept(OV_KEY - i64::from(modified)),
                            };
                        }
                        match hit {
                            // (in passthrough only its own toggle is taken)
                            Some(b) if passthrough && !allowed.contains(&b) => FilterResult::Forward,
                            Some(b) if pressed => FilterResult::Intercept(b),
                            _ => FilterResult::Forward,
                        }
                    },
                );
                match hit {
                    Some(OV_SWALLOW) => {}
                    Some(k) if k <= OV_KEY => self.overview_key((OV_KEY - k) as u32),
                    Some(vt) if vt < 0 => udev::change_vt(self, (-vt) as i32),
                    Some(b) => self.push(3, [b, 0, 0, 0]),
                    None => {}
                }
                if let Some((sym, ch)) = lock_key {
                    lock::key(self, sym, ch);
                }
                if self.locked {
                    self.mod_bits = after;
                    self.mod_tap = None;
                    return;
                }
                self.mod_tap_key(pressed, after, &app);
            }
            InputEvent::PointerMotionAbsolute { event, .. } => {
                self.cursor_activity();
                let Some(output) = self.space.outputs().next().cloned() else {
                    return;
                };
                let Some(geo) = self.space.output_geometry(&output) else {
                    return;
                };
                let pos = event.position_transformed(geo.size) + geo.loc.to_f64();
                self.pointer_to(pos, event.time_msec());
            }
            // a mouse or touchpad on a TTY moves the pointer by a delta, kept on the screens
            InputEvent::PointerMotion { event, .. } => {
                self.cursor_activity();
                let Some(pointer) = self.seat.get_pointer() else {
                    return;
                };
                let Some((lo, hi)) = udev::pointer_bounds(self) else {
                    return;
                };
                let p = pointer.current_location() + event.delta();
                let pos = (p.x.clamp(lo.x, hi.x), p.y.clamp(lo.y, hi.y)).into();
                self.pointer_to(pos, event.time_msec());
            }
            InputEvent::PointerButton { event, .. } => {
                self.cursor_activity();
                let Some(pointer) = self.seat.get_pointer() else {
                    return;
                };
                let serial = SERIAL_COUNTER.next_serial();
                let pos = pointer.current_location();
                // locked: the button to a locker's surface (the pointer's focus), no binding
                if self.locked {
                    let (button, state) = (event.button_code(), event.state());
                    pointer.button(self, &ButtonEvent { button, state, serial, time: event.time_msec() });
                    pointer.frame(self);
                    return;
                }
                // the release of a button taken by a binding
                if event.state() == ButtonState::Released && self.swallowed == Some(event.button_code()) {
                    self.swallowed = None;
                    return;
                }
                // the overview: a click picks the window under it
                if self.overview.is_some() {
                    if event.state() == ButtonState::Pressed {
                        let pick = self.overview.as_ref().and_then(|o| o.hovered.and_then(|i| o.cells.get(i)).map(|c| c.window));
                        if let Some(w) = pick {
                            self.overview_pick(w);
                        }
                    }
                    return;
                }
                if self.grabbing {
                    // the grab ends with the button: the clients never see either
                    if event.state() == ButtonState::Released {
                        self.grabbing = false;
                        self.push(10, [0, 0, 0, 0]);
                    }
                    return;
                }
                if event.state() == ButtonState::Pressed {
                    // (Mod used with a button is no tap)
                    self.mod_tap = None;
                    let id = self.window_at(pos);
                    let app = self.focused_app();
                    let bound = self
                        .buttons
                        .get(&(self.mods_now(), event.button_code()))
                        .and_then(|l| pick_binding(l, &app));
                    // a move / resize grab bound to this button (Mod + left / right) on a window
                    if let Some(g @ (-1 | -2)) = bound {
                        if id != 0 {
                            self.grabbing = true;
                            let which = if g == -1 { 1 } else { 3 };
                            self.push(8, [id, which, pos.x as i64, pos.y as i64]);
                            return;
                        }
                    }
                    // any other bound button: the window manager's (the window never sees it)
                    if let Some(b) = bound.filter(|b| *b > 0) {
                        self.swallowed = Some(event.button_code());
                        self.push(11, [b, 0, 0, 0]);
                        return;
                    }
                    // otherwise the window manager decides focus: report the click
                    if id != 0 {
                        self.push(6, [id, 0, 0, 0]);
                    }
                }
                let button = event.button_code();
                let state = event.state();
                pointer.button(self, &ButtonEvent { button, state, serial, time: event.time_msec() });
                pointer.frame(self);
            }
            // the wheel and touchpad scrolling, to the window under the pointer (as smallvil)
            InputEvent::PointerAxis { event, .. } => {
                self.cursor_activity();
                let source = event.source();
                let amount = |axis| {
                    event
                        .amount(axis)
                        .unwrap_or_else(|| event.amount_v120(axis).unwrap_or(0.0) * 15.0 / 120.)
                };
                // rwl's scroll_factor: the touchpad's for finger/continuous scrolling, else the mouse's
                let factor = match source {
                    AxisSource::Finger | AxisSource::Continuous => self.input_cfg.touchpad.scroll_factor,
                    _ => self.input_cfg.mouse.scroll_factor,
                };
                let mut frame = AxisFrame::new(event.time_msec()).source(source);
                for axis in [Axis::Horizontal, Axis::Vertical] {
                    let v = amount(axis);
                    if v != 0.0 {
                        frame = frame.value(axis, v * factor);
                        if let Some(d) = event.amount_v120(axis) {
                            frame = frame.v120(axis, (d * factor) as i32);
                        }
                    }
                    if source == AxisSource::Finger && event.amount(axis) == Some(0.0) {
                        frame = frame.stop(axis);
                    }
                }
                if let Some(pointer) = self.seat.get_pointer() {
                    pointer.axis(self, frame);
                    pointer.frame(self);
                }
            }
            _ => {}
        }
    }

    /// Housekeeping after a round of events: space bookkeeping, popups, flush to clients.
    fn settle(&mut self) {
        // (a view change the window manager announced is laid out by now)
        self.fx.settled();
        lock::tick(self);
        ipc::settle(self);
        hooks::drain(self);
        hooks::settle(self);
        self.space.refresh();
        self.restack();
        self.refresh_pointer();
        self.popups.cleanup();
        // headless with AXRWL_FRAMELOG=FILE: frames as a screen would show them, logged
        self.log_frames();
        self.fifo_tick();
        // the overview's zoom: each frame differs while it runs; a closed one goes once back
        for ov in self.overview.iter_mut().chain(self.overview_closing.iter_mut()) {
            if ov.animating() {
                ov.changed();
            }
        }
        if self.overview_closing.as_ref().is_some_and(|o| !o.animating()) {
            self.overview_closing = None;
        }
        // rwl's cursor_timeout: the pointer idle that long is hidden (its screen redrawn below)
        let timeout = self.input_cfg.cursor_timeout;
        if !self.cursor_hidden && timeout > 0 && self.cursor_active.elapsed() >= Duration::from_secs(timeout) {
            self.cursor_hidden = true;
        }
        // on a TTY: back from a suspend (gamma ramps put back), each screen redrawn when something
        // on it changed
        udev::after_round(self);
        udev::render_all(self);
        let _ = self.dh.flush_clients();
    }
}

impl Core {
    /// The overview closed (whether it was open): it zooms back as it is drawn (rwl's), taking
    /// no more input.
    pub(crate) fn close_overview(&mut self) -> bool {
        let Some(mut ov) = self.overview.take() else { return false };
        if ov.begin_close() {
            self.overview_closing = Some(ov);
        }
        true
    }

    /// The pointer moved, clicked or scrolled (or was warped, or the session resumed): shown
    /// again, and its idle time (rwl's cursor_timeout) starts over.
    pub(crate) fn cursor_activity(&mut self) {
        self.cursor_active = Instant::now();
        self.cursor_hidden = false;
    }

    /// rwl's effects moved on a frame (a window fades in from its first buffer); whether any
    /// still moves.
    fn advance_fx(&mut self) -> bool {
        let Core { fx, windows, input_cfg, .. } = self;
        fx.advance(&input_cfg.effects, |id| windows.get(&id).is_some_and(|w| w.geometry().size.w > 0))
    }

    /// rwl's render gate: whether `output` keeps its last frame a little longer because a tiled
    /// window on it has not yet drawn at the size it was last sent — a new one (nothing drawn yet:
    /// up to 250 ms, rwl's 100 too short for an SDL program starting OpenGL) or one resized by the
    /// layout (up to 32 ms). Without it the frames in between
    /// show a new window's empty cell, its neighbours at their old sizes, a view sliding in
    /// without it; with it the new layout shows at once. (Behind = its last acked and drawn
    /// configure is not the size asked: a terminal rounding to whole cells has caught up too.)
    fn hold_frame(&mut self, output: &Output) -> bool {
        if self.locked {
            return false;
        }
        let mut budget = 0u64;
        for (id, w) in &self.windows {
            if self.modes.get(id) != Some(&0) {
                continue;
            }
            // (from its place, not the space's screens of it: those are as of the last refresh,
            // and a window just placed is in none yet)
            let screen = self.space.output_geometry(output);
            let on_screen = self
                .space
                .element_geometry(w)
                .filter(|g| g.loc.x > -50_000)
                .is_some_and(|g| screen.is_some_and(|o| o.overlaps(g)));
            if !on_screen {
                continue;
            }
            // (an X11 window: the size it was given against its surface's buffer)
            let (asked, drawn, has_buffer) = if let Some(t) = w.toplevel() {
                let asked = t.with_pending_state(|s| s.size);
                (asked, t.with_committed_state(|c| c.and_then(|c| c.size)), w.geometry().size.w > 0)
            } else if let Some(x) = w.x11_surface() {
                let size = surface_of(w).and_then(|s| {
                    smithay::backend::renderer::utils::with_renderer_surface_state(&s, |st| st.surface_size()).flatten()
                });
                (Some(x.geometry().size), size, size.is_some())
            } else {
                continue;
            };
            if asked.is_some() && asked != drawn {
                budget = budget.max(if has_buffer { 32 } else { 250 });
            }
        }
        let name = output.name();
        if budget == 0 {
            self.gate_since.remove(&name);
            return false;
        }
        let since = *self.gate_since.entry(name.clone()).or_insert_with(std::time::Instant::now);
        if since.elapsed() < Duration::from_millis(budget) {
            return true;
        }
        // (too long: the best frame there is, and a fresh budget for the next change)
        self.gate_since.remove(&name);
        false
    }

    /// wp-fifo: a client's content update waiting on its barrier (rwl's FIFO presentation) goes
    /// on once a frame interval (16 ms) has passed — released here from the loop, every surface
    /// at once, shown or not: released only by frames presented, a client waiting on a screen
    /// with nothing else changing (no frame) or on a hidden window would wait for ever.
    fn fifo_tick(&mut self) {
        use smithay::wayland::compositor::{TraversalAction, with_surface_tree_downward};
        use smithay::wayland::fifo::FifoBarrierCachedState;
        if self.last_fifo.is_some_and(|t| t.elapsed() < Duration::from_millis(16)) {
            return;
        }
        self.last_fifo = Some(std::time::Instant::now());
        let mut roots: Vec<WlSurface> = self.windows.values().filter_map(surface_of).collect();
        let popups: Vec<WlSurface> = roots
            .iter()
            .flat_map(|r| PopupManager::popups_for_surface(r).map(|(p, _)| p.wl_surface().clone()).collect::<Vec<_>>())
            .collect();
        roots.extend(popups);
        for o in self.space.outputs() {
            roots.extend(layer_map_for_output(o).layers().map(|l| l.wl_surface().clone()));
        }
        roots.extend(self.lock_surfaces.iter().map(|(s, _)| s.wl_surface().clone()));
        if let CursorImageStatus::Surface(s) = &self.cursor_status {
            roots.push(s.clone());
        }
        let mut clients: Vec<Client> = Vec::new();
        for root in &roots {
            with_surface_tree_downward(
                root,
                (),
                |_, _, _| TraversalAction::DoChildren(()),
                |s, states, _| {
                    let barrier = states.cached_state.get::<FifoBarrierCachedState>().current().barrier.take();
                    if let Some(b) = barrier {
                        b.signal();
                        if let Some(c) = s.client().filter(|c| !clients.iter().any(|x| x.id() == c.id())) {
                            clients.push(c);
                        }
                    }
                },
                |_, _, _| true,
            );
        }
        let dh = self.dh.clone();
        for c in clients {
            self.client_compositor_state(&c).blocker_cleared(self, &dh);
        }
    }

    /// Headless, AXRWL_FRAMELOG=FILE: a 60 Hz screen simulated — each frame held (the render
    /// gate) or "drawn": what it would show (each window on the first screen: its place, its
    /// buffer's size; none yet: `-`) appended to FILE when it differs from the last; the clients
    /// get their frame callbacks either way, as from a screen.
    fn log_frames(&mut self) {
        use std::io::Write as _;
        let Some(path) = std::env::var_os("AXRWL_FRAMELOG").filter(|_| self.headless) else { return };
        if self.last_frame.is_some_and(|t| t.elapsed() < Duration::from_millis(16)) {
            return;
        }
        self.last_frame = Some(std::time::Instant::now());
        let Some(o) = self.space.outputs().next().cloned() else { return };
        self.space.refresh();
        let held = self.hold_frame(&o);
        let line = if held {
            "held".to_owned()
        } else {
            let mut ws: Vec<String> = self
                .windows
                .iter()
                .filter_map(|(id, w)| {
                    let l = self.space.element_location(w).filter(|l| l.x > -50_000)?;
                    let g = w.geometry().size;
                    let buf = if g.w > 0 { format!("{}x{}", g.w, g.h) } else { "-".into() };
                    Some(format!("{id}@{},{}:{buf}", l.x, l.y))
                })
                .collect();
            ws.sort();
            ws.join(" ")
        };
        if self.frame_line.as_deref() != Some(line.as_str()) {
            if let Ok(mut f) = std::fs::OpenOptions::new().create(true).append(true).open(path) {
                let _ = writeln!(f, "{:>6} ms  {line}", self.start.elapsed().as_millis());
            }
            self.frame_line = Some(line);
        }
        frame_callbacks(self, &o);
    }

    /// dwl's layers: tiled windows at the bottom, floating ones above, fullscreen on top — a
    /// focused tiled window (raised as it is focused) never covers a floating one. Stable: each
    /// kind keeps its own order.
    fn restack(&mut self) {
        let rank = |core: &Core, w: &Window| {
            let id = core.windows.iter().find(|(_, x)| *x == w).map(|(i, _)| *i);
            match id.and_then(|i| core.modes.get(&i)) {
                Some(3) => 2,
                Some(1 | 2) => 1,
                _ => 0,
            }
        };
        let order: Vec<(u8, Window)> = self.space.elements().map(|w| (rank(self, w), w.clone())).collect();
        if order.windows(2).all(|p| p[0].0 <= p[1].0) {
            return;
        }
        for r in 1..=2 {
            for (k, w) in &order {
                if *k == r {
                    self.space.raise_element(w, false);
                }
            }
        }
    }
}

#[derive(Default)]
struct ClientState {
    compositor_state: CompositorClientState,
}
impl ClientData for ClientState {
    fn initialized(&self, _: ClientId) {}
    fn disconnected(&self, _: ClientId, _: DisconnectReason) {}
}

// ─── Smithay handlers (as smallvil's, without any window placement) ─────────────────────────────

impl SeatHandler for Core {
    type KeyboardFocus = WlSurface;
    type PointerFocus = WlSurface;
    type TouchFocus = WlSurface;
    fn seat_state(&mut self) -> &mut SeatState<Core> {
        &mut self.seat_state
    }
    fn cursor_image(&mut self, _: &Seat<Self>, status: CursorImageStatus) {
        self.cursor_status = status;
    }
    fn focus_changed(&mut self, seat: &Seat<Self>, focused: Option<&WlSurface>) {
        let client = focused.and_then(|s| self.dh.get_client(s.id()).ok());
        set_data_device_focus(&self.dh, seat, client);
    }
    /// Caps / Num / Scroll Lock changed by a key: the keyboards' lights follow (rwl's)
    fn led_state_changed(&mut self, _: &Seat<Self>, leds: smithay::input::keyboard::LedState) {
        udev::set_leds(self, leds);
    }
}

impl SelectionHandler for Core {
    type SelectionUserData = ();
}
impl DataDeviceHandler for Core {
    fn data_device_state(&mut self) -> &mut DataDeviceState {
        &mut self.data_device_state
    }
}
/// Drag and drop (rwl's handlers/seat.rs): a client starting a drag gets a DnD grab, which
/// offers the data to the surfaces the pointer crosses and drops it where it is let go. Smithay's
/// default refused every drag (it cancels the source): files dragged from ripdrag or dragon went
/// nowhere.
impl WaylandDndGrabHandler for Core {
    fn dnd_requested<S: smithay::input::dnd::Source + 'static>(
        &mut self,
        source: S,
        icon: Option<WlSurface>,
        seat: Seat<Self>,
        serial: smithay::utils::Serial,
        type_: smithay::input::dnd::GrabType,
    ) {
        use smithay::input::dnd::{DnDGrab, GrabType};
        self.dnd_icon = icon;
        match type_ {
            GrabType::Pointer => {
                let Some(pointer) = seat.get_pointer() else { return };
                let Some(start) = pointer.grab_start_data() else { return };
                let grab = DnDGrab::new_pointer(&self.dh, start, source, seat);
                pointer.set_grab(self, grab, serial, smithay::input::pointer::Focus::Keep);
            }
            GrabType::Touch => {
                let Some(touch) = seat.get_touch() else { return };
                let Some(start) = touch.grab_start_data() else { return };
                let grab = DnDGrab::new_touch(&self.dh, start, source, seat);
                touch.set_grab(self, grab, serial);
            }
        }
    }
}
impl smithay::input::dnd::DndGrabHandler for Core {
    fn dropped(
        &mut self,
        _target: Option<smithay::input::dnd::DndTarget<'_, Self>>,
        _validated: bool,
        _seat: Seat<Self>,
        _location: Point<f64, Logical>,
    ) {
        self.dnd_icon = None;
    }
    fn cancelled(&mut self, _seat: Seat<Self>, _location: Point<f64, Logical>) {
        self.dnd_icon = None;
    }
}

/// The drag icon's elements, at `pointer` (in the output's coordinates), while a drag is on.
pub(crate) fn dnd_icon_elements(
    renderer: &mut GlesRenderer,
    icon: Option<&WlSurface>,
    pointer: Point<f64, Logical>,
) -> Vec<scene::ScreenElement> {
    let Some(icon) = icon.filter(|s| s.is_alive()) else { return Vec::new() };
    let at = pointer.to_physical(1.0).to_i32_round();
    smithay::backend::renderer::element::surface::render_elements_from_surface_tree(
        renderer,
        icon,
        at,
        1.0,
        1.0,
        smithay::backend::renderer::element::Kind::Unspecified,
    )
    .into_iter()
    .map(scene::ScreenElement::Surface)
    .collect()
}
impl OutputHandler for Core {}

impl CompositorHandler for Core {
    fn compositor_state(&mut self) -> &mut CompositorState {
        &mut self.compositor_state
    }
    fn client_compositor_state<'a>(&self, client: &'a Client) -> &'a CompositorClientState {
        // (XWayland is a client Smithay inserts with its own data)
        if let Some(x) = client.get_data::<smithay::xwayland::XWaylandClientData>() {
            return &x.compositor_state;
        }
        &client
            .get_data::<ClientState>()
            .expect("every client is inserted with a ClientState or XWayland's data")
            .compositor_state
    }
    fn new_surface(&mut self, surface: &WlSurface) {
        smithay::wayland::compositor::add_pre_commit_hook::<Self, _>(surface, |core, _dh, surface| {
            crate::udev::pre_commit(core, surface);
        });
    }
    fn commit(&mut self, surface: &WlSurface) {
        on_commit_buffer_handler::<Self>(surface);
        if !is_sync_subsurface(surface) {
            let mut root = surface.clone();
            while let Some(parent) = get_parent(&root) {
                root = parent;
            }
            if let Some(window) = self
                .space
                .elements()
                .find(|w| w.wl_surface().is_some_and(|s| *s == root))
            {
                window.on_commit();
            }
            // a floating window at its own size: centred again as its size settles
            if let Some(id) = self.id_of(&root) {
                if self.centred.contains_key(&id) {
                    self.centre(id);
                }
            }
            // the window the window manager focused, now that it has a surface (an X11 window)
            if self.wm_focus_id != 0 && self.layer_focus.is_none() && !self.locked {
                let target = self.windows.get(&self.wm_focus_id).and_then(surface_of);
                if let (Some(kb), Some(t)) = (self.seat.get_keyboard(), target) {
                    if kb.current_focus().as_ref() != Some(&t) {
                        self.wm_focus = Some(t.clone());
                        let serial = SERIAL_COUNTER.next_serial();
                        kb.set_focus(self, Some(t), serial);
                        if let Some(w) = self.windows.get(&self.wm_focus_id).cloned() {
                            x11_input_focus(self, &w, serial);
                        }
                    }
                }
            }
        }
        // a toplevel's first commit: its app id and title are set, so the window manager can
        // match its rules; its first configure waits for the window manager's
        // `axrwl_set_geometry`, which then carries its size
        if let Some(id) = self.id_of(surface) {
            let sent = with_states(surface, |states| {
                states
                    .data_map
                    .get::<XdgToplevelSurfaceData>()
                    .and_then(|d| d.lock().ok().map(|d| d.initial_configure_sent))
                    .unwrap_or(true)
            });
            if !sent && self.announced.insert(id) {
                self.fx.opened(&self.input_cfg.effects, id);
                hooks::window_rule(self, id);
                self.push(1, [id, 0, 0, 0]);
            }
        }
        // a layer surface (the bar): laid out on its screen, configured the first time; one
        // asking for the keyboard (the bar's prompt) gets it
        let outputs: Vec<Output> = self.space.outputs().cloned().collect();
        for o in &outputs {
            let layer = layer_map_for_output(o)
                .layer_for_surface(surface, WindowSurfaceType::TOPLEVEL)
                .cloned();
            if let Some(layer) = layer {
                layer_map_for_output(o).arrange();
                let sent = with_states(surface, |states| {
                    states
                        .data_map
                        .get::<LayerSurfaceData>()
                        .and_then(|d| d.lock().ok().map(|d| d.initial_configure_sent))
                        .unwrap_or(true)
                });
                if !sent {
                    layer.layer_surface().send_configure();
                }
                self.layer_keyboard(&layer);
                self.report_output(o);
            }
        }
        self.popups.commit(surface);
        if let Some(PopupKind::Xdg(xdg)) = self.popups.find_popup(surface) {
            if !xdg.is_initial_configure_sent() {
                let _ = xdg.send_configure();
            }
        }
    }
}

impl BufferHandler for Core {
    fn buffer_destroyed(&mut self, _: &wl_buffer::WlBuffer) {}
}
impl ShmHandler for Core {
    fn shm_state(&self) -> &ShmState {
        &self.shm_state
    }
}

impl XdgShellHandler for Core {
    fn xdg_shell_state(&mut self) -> &mut XdgShellState {
        &mut self.xdg_shell_state
    }
    fn new_toplevel(&mut self, surface: ToplevelSurface) {
        let id = self.next_id;
        self.next_id += 1;
        let window = Window::new_wayland_window(surface);
        // mapped off-screen until the window manager places it
        self.space.map_element(window.clone(), (-100_000, -100_000), false);
        self.windows.insert(id, window);
        // reported at its first commit, when its app id and title are known (window rules)
    }
    fn toplevel_destroyed(&mut self, surface: ToplevelSurface) {
        if let Some(id) = self.id_of(surface.wl_surface()) {
            self.window_gone(id);
        }
    }
    // a window asking for fullscreen (a video player's `f`): the window manager decides
    // (event 18: window, on)
    fn fullscreen_request(&mut self, surface: ToplevelSurface, _: Option<wl_output::WlOutput>) {
        if let Some(id) = self.id_of(surface.wl_surface()) {
            self.push(18, [id, 1, 0, 0]);
        }
    }
    fn unfullscreen_request(&mut self, surface: ToplevelSurface) {
        if let Some(id) = self.id_of(surface.wl_surface()) {
            self.push(18, [id, 0, 0, 0]);
        }
    }
    fn new_popup(&mut self, surface: PopupSurface, _: PositionerState) {
        self.unconstrain_popup(&surface);
        let _ = self.popups.track_popup(PopupKind::Xdg(surface));
    }
    fn reposition_request(&mut self, surface: PopupSurface, positioner: PositionerState, token: u32) {
        surface.with_pending_state(|state| {
            state.geometry = positioner.get_geometry();
            state.positioner = positioner;
        });
        self.unconstrain_popup(&surface);
        surface.send_repositioned(token);
    }
    fn move_request(&mut self, _: ToplevelSurface, _: wl_seat::WlSeat, _: Serial) {}
    fn resize_request(
        &mut self,
        _: ToplevelSurface,
        _: wl_seat::WlSeat,
        _: Serial,
        _: smithay::reexports::wayland_protocols::xdg::shell::server::xdg_toplevel::ResizeEdge,
    ) {
    }
    fn grab(&mut self, _: PopupSurface, _: wl_seat::WlSeat, _: Serial) {}
}

// Windows are never decorated by the client: no title bar, no minimize/maximize/close buttons
// (they belong to a floating desktop, not to a tiling one). Every window is told the compositor
// decorates it (server-side) — and it draws nothing, as dwl. Without this protocol a client such
// as foot falls back to drawing its own title bar.
impl XdgDecorationHandler for Core {
    fn new_decoration(&mut self, toplevel: ToplevelSurface) {
        server_side(&toplevel);
    }
    fn request_mode(&mut self, toplevel: ToplevelSurface, _: DecorationMode) {
        server_side(&toplevel);
    }
    fn unset_mode(&mut self, toplevel: ToplevelSurface) {
        server_side(&toplevel);
    }
}

/// Server-side decorations for `toplevel`, sent at once unless its first configure is still to
/// come (it then carries them).
fn server_side(toplevel: &ToplevelSurface) {
    toplevel.with_pending_state(|state| state.decoration_mode = Some(DecorationMode::ServerSide));
    if toplevel.is_initial_configure_sent() {
        toplevel.send_pending_configure();
    }
}

// Layer surfaces (wlr-layer-shell): rwl's bar, and any other bar, launcher or notification
// daemon. Each goes on its screen's layer map (the screen given, else the first); what it
// reserves (an exclusive zone) is taken from the windows' area.
impl WlrLayerShellHandler for Core {
    fn shell_state(&mut self) -> &mut WlrLayerShellState {
        &mut self.layer_shell_state
    }
    fn new_layer_surface(&mut self, surface: WlrLayerSurface, output: Option<wl_output::WlOutput>, _: WlrLayer, namespace: String) {
        let output = output
            .as_ref()
            .and_then(Output::from_resource)
            .or_else(|| self.space.outputs().next().cloned());
        let Some(output) = output else { return };
        let _ = layer_map_for_output(&output).map_layer(&LayerSurface::new(surface, namespace));
    }
    fn layer_destroyed(&mut self, surface: WlrLayerSurface) {
        let outputs: Vec<Output> = self.space.outputs().cloned().collect();
        for o in &outputs {
            let mut map = layer_map_for_output(o);
            let gone = map.layers().find(|l| l.layer_surface() == &surface).cloned();
            if let Some(l) = gone {
                map.unmap_layer(&l);
            }
        }
        if self.layer_focus.as_ref() == Some(surface.wl_surface()) {
            self.layer_focus = None;
            if let Some(kb) = self.seat.get_keyboard() {
                let back = self.wm_focus.clone().filter(Resource::is_alive);
                kb.set_focus(self, back, SERIAL_COUNTER.next_serial());
            }
        }
        self.layers_changed();
    }
}

impl PrimarySelectionHandler for Core {
    fn primary_selection_state(&mut self) -> &mut PrimarySelectionState {
        &mut self.primary_selection_state
    }
}

impl FractionalScaleHandler for Core {
    fn new_fractional_scale(&mut self, surface: WlSurface) {
        // the first screen's scale (a monitor rule's); a window placed is told its own screen's
        // (`axrwl_place`)
        let scale = self.output.as_ref().map_or(1.0, |o| o.current_scale().fractional_scale());
        with_states(&surface, |states| {
            with_fractional_scale(states, |fs| fs.set_preferred_scale(scale));
        });
    }
}

impl XdgToplevelIconHandler for Core {}

// (cursor shapes need it: a drawing tablet's tool is not given images of its own)
impl smithay::input::tablet::TabletSeatHandler for Core {
    type ToolFocus = WlSurface;
}

// One app focusing another (a link clicked in a terminal opening in the browser): rwl's rules —
// a token counts only with the serial of an input event; it may take the focus only when made by
// the focused app from an input no older than the keyboard's entering it (else the window is
// only marked urgent). The window manager decides (event 17: window, may focus).
impl XdgActivationHandler for Core {
    fn activation_state(&mut self) -> &mut XdgActivationState {
        &mut self.xdg_activation_state
    }
    fn token_created(&mut self, _token: XdgActivationToken, data: XdgActivationTokenData) -> bool {
        let Some((serial, _)) = data.serial else { return false };
        let focused = self
            .seat
            .get_keyboard()
            .and_then(|kb| {
                let fresh = kb.last_enter().is_some_and(|le| serial.is_no_older_than(&le));
                if fresh { kb.current_focus() } else { None }
            })
            .and_then(|s| s.client())
            .map(|c| c.id());
        if focused.is_some() && focused == data.client_id {
            data.user_data.insert_if_missing_threadsafe(|| FocusAllowed);
        }
        true
    }
    fn request_activation(&mut self, token: XdgActivationToken, data: XdgActivationTokenData, surface: WlSurface) {
        self.xdg_activation_state.remove_token(&token);
        let Some(id) = self.id_of(&surface) else { return };
        let may = data.user_data.get::<FocusAllowed>().is_some()
            && data.timestamp.elapsed() < std::time::Duration::from_secs(10);
        self.push(17, [id, i64::from(may), 0, 0]);
    }
}

/// A token made from an input in the focused app: it may take the focus.
struct FocusAllowed;

// Buffers a client renders on the GPU (on a TTY, imported on the first GPU; no GPU of ours in a
// window or headless: refused, and the client falls back to shared memory)
impl smithay::wayland::drm_syncobj::DrmSyncobjHandler for Core {
    fn drm_syncobj_state(&mut self) -> Option<&mut smithay::wayland::drm_syncobj::DrmSyncobjState> {
        self.udev.as_mut()?.syncobj.as_mut()
    }
}

impl DmabufHandler for Core {
    fn dmabuf_state(&mut self) -> &mut DmabufState {
        &mut self.dmabuf_state
    }
    fn dmabuf_imported(&mut self, _: &DmabufGlobal, dmabuf: Dmabuf, notifier: ImportNotifier) {
        if udev::import_dmabuf(self, &dmabuf) {
            let _ = notifier.successful::<Core>();
        } else {
            notifier.failed();
        }
    }
}

impl WlrDataControlHandler for Core {
    fn data_control_state(&mut self) -> &mut WlrDataControlState {
        &mut self._wlr_data_control_state
    }
}
impl ExtDataControlHandler for Core {
    fn data_control_state(&mut self) -> &mut ExtDataControlState {
        &mut self._ext_data_control_state
    }
}

impl XWaylandShellHandler for Core {
    fn xwayland_shell_state(&mut self) -> &mut XWaylandShellState {
        &mut self.xwayland_shell_state
    }
}

// X11 windows (rwl's XWayland): a managed one is a window like any other — reported to the
// window manager, placed by it (`axrwl_place` configures it), focused, closed; an
// override-redirect one (a menu, a tooltip) is shown where the X client puts it.
impl XwmHandler for Core {
    fn xwm_state(&mut self, _: XwmId) -> &mut X11Wm {
        // (only called while a window manager is running)
        self.xwm.as_mut().expect("an X11 event without the X11 window manager")
    }
    fn new_window(&mut self, _: XwmId, _: X11Surface) {}
    fn new_override_redirect_window(&mut self, _: XwmId, _: X11Surface) {}
    fn map_window_request(&mut self, _: XwmId, x: X11Surface) {
        if x.set_mapped(true).is_err() || self.id_of_x11(&x).is_some() {
            return;
        }
        let id = self.next_id;
        self.next_id += 1;
        let window = Window::new_x11_window(x);
        self.space.map_element(window.clone(), (-100_000, -100_000), false);
        self.windows.insert(id, window);
        // its class and title are known: the window manager can match its rules
        self.announced.insert(id);
        self.fx.opened(&self.input_cfg.effects, id);
        hooks::window_rule(self, id);
        self.push(1, [id, 0, 0, 0]);
    }
    fn mapped_override_redirect_window(&mut self, _: XwmId, x: X11Surface) {
        let loc = x.geometry().loc;
        let w = Window::new_x11_window(x);
        self.space.map_element(w.clone(), loc, true);
        self.x11_or.push(w);
    }
    fn unmapped_window(&mut self, _: XwmId, x: X11Surface) {
        self.x11_gone(&x);
        if !x.is_override_redirect() {
            let _ = x.set_mapped(false);
        }
    }
    fn destroyed_window(&mut self, _: XwmId, x: X11Surface) {
        self.x11_gone(&x);
    }
    // a tiled (or fullscreen) window keeps the place the layout gave it; a floating one moves
    // and resizes as it asks
    fn configure_request(
        &mut self,
        _: XwmId,
        x: X11Surface,
        nx: Option<i32>,
        ny: Option<i32>,
        nw: Option<u32>,
        nh: Option<u32>,
        _: Option<Reorder>,
    ) {
        let id = self.id_of_x11(&x);
        let mode = id.and_then(|i| self.modes.get(&i).copied());
        let w = id.and_then(|i| self.windows.get(&i).cloned());
        let mut geo = x.geometry();
        if let Some(loc) = w.as_ref().and_then(|w| self.space.element_location(w)) {
            geo.loc = loc;
        }
        if matches!(mode, Some(0 | 3)) {
            let _ = x.configure(geo);
            return;
        }
        if let Some(v) = nx {
            geo.loc.x = v;
        }
        if let Some(v) = ny {
            geo.loc.y = v;
        }
        if let Some(v) = nw {
            geo.size.w = i32::try_from(v).unwrap_or(geo.size.w);
        }
        if let Some(v) = nh {
            geo.size.h = i32::try_from(v).unwrap_or(geo.size.h);
        }
        let _ = x.configure(geo);
        // (centred at its own size by the window manager: centred again at the new size)
        if let Some(i) = id {
            if self.centred.contains_key(&i) {
                self.centre(i);
            } else if let Some(w) = w {
                if self.space.element_location(&w).is_some_and(|l| l.x > -50_000) {
                    self.space.map_element(w, geo.loc, false);
                }
            }
        }
    }
    fn configure_notify(&mut self, _: XwmId, x: X11Surface, geometry: Rectangle<i32, Logical>, _: Option<u32>) {
        // a menu or tooltip moving itself
        if let Some(w) = self.x11_or.iter().find(|w| w.x11_surface() == Some(&x)).cloned() {
            self.space.map_element(w, geometry.loc, false);
        }
    }
    fn resize_request(&mut self, _: XwmId, _: X11Surface, _: u32, _: X11ResizeEdge) {}
    fn move_request(&mut self, _: XwmId, _: X11Surface, _: u32) {}
    fn fullscreen_request(&mut self, _: XwmId, x: X11Surface) {
        if let Some(id) = self.id_of_x11(&x) {
            self.push(18, [id, 1, 0, 0]);
        }
    }
    fn unfullscreen_request(&mut self, _: XwmId, x: X11Surface) {
        if let Some(id) = self.id_of_x11(&x) {
            self.push(18, [id, 0, 0, 0]);
        }
    }
    fn disconnected(&mut self, _: XwmId) {
        self.xwm = None;
        self.xdisplay = None;
        let dead: Vec<i64> = self.windows.iter().filter(|(_, w)| w.x11_surface().is_some()).map(|(i, _)| *i).collect();
        for id in dead {
            self.window_gone(id);
        }
        for w in std::mem::take(&mut self.x11_or) {
            self.space.unmap_elem(&w);
        }
    }
}

impl Core {
    /// An X11 window unmapped or destroyed: a managed one is gone (event 2); a menu leaves.
    fn x11_gone(&mut self, x: &X11Surface) {
        if let Some(id) = self.id_of_x11(x) {
            self.window_gone(id);
            // (menus a closing window leaves behind would stay on screen)
            for w in std::mem::take(&mut self.x11_or) {
                self.space.unmap_elem(&w);
            }
            return;
        }
        if let Some(i) = self.x11_or.iter().position(|w| w.x11_surface() == Some(x)) {
            let w = self.x11_or.remove(i);
            self.space.unmap_elem(&w);
        }
    }
}

/// Starts XWayland (rwl's): X11 programs started afterwards get its DISPLAY (`axrwl_spawn`).
/// The server is the one the core was built with (AXRWL_XWAYLAND), else `Xwayland` on PATH;
/// AXRWL_NO_XWAYLAND=1 turns it off.
fn start_xwayland(event_loop: &mut EventLoop<'static, Core>, core: &mut Core) {
    if std::env::var_os("AXRWL_NO_XWAYLAND").is_some_and(|v| !v.is_empty()) {
        return;
    }
    let mut path = std::env::var("PATH").unwrap_or_default();
    if let Some(dir) = option_env!("AXRWL_XWAYLAND").and_then(|p| std::path::Path::new(p).parent()) {
        path = format!("{}:{path}", dir.display());
    }
    let spawned = XWayland::spawn(
        &core.dh,
        None,
        [("PATH", path)],
        std::iter::empty::<String>(),
        false,
        std::process::Stdio::null(),
        std::process::Stdio::null(),
        |_| {},
    );
    let (xwayland, client) = match spawned {
        Ok(v) => v,
        Err(e) => {
            eprintln!("axrwl: XWayland did not start (X11 programs will not open): {e}");
            return;
        }
    };
    let handle = event_loop.handle();
    let res = event_loop.handle().insert_source(xwayland, move |event, (), core| match event {
        XWaylandEvent::Ready { x11_socket, display_number } => {
            match X11Wm::start_wm(handle.clone(), &core.dh, x11_socket, client.clone()) {
                Ok(wm) => {
                    core.xwm = Some(wm);
                    core.xdisplay = Some(display_number);
                }
                Err(e) => eprintln!("axrwl: the X11 window manager did not start: {e}"),
            }
        }
        XWaylandEvent::Error => eprintln!("axrwl: XWayland stopped at its start"),
    });
    if let Err(e) = res {
        eprintln!("axrwl: XWayland: {e}");
    }
}

smithay::delegate_dispatch2!(Core);

// ─── setup ──────────────────────────────────────────────────────────────────────────────────────

fn new_core(event_loop: &mut EventLoop<'static, Core>, display: Display<Core>) -> Option<Core> {
    let dh = display.handle();
    let compositor_state = CompositorState::new::<Core>(&dh);
    let xdg_shell_state = XdgShellState::new::<Core>(&dh);
    let shm_state = ShmState::new::<Core>(&dh, vec![]);
    let layer_shell_state = WlrLayerShellState::new::<Core>(&dh);
    let primary_selection_state = PrimarySelectionState::new::<Core>(&dh);
    let xdg_activation_state = XdgActivationState::new::<Core>(&dh);
    let fractional_scale_state = FractionalScaleManagerState::new::<Core>(&dh);
    let cursor_shape_state = CursorShapeManagerState::new::<Core>(&dh);
    let viewporter_state = ViewporterState::new::<Core>(&dh);
    let toplevel_icon_state = XdgToplevelIconManager::new::<Core>(&dh);
    let text_input_state = TextInputManagerState::new::<Core>(&dh);
    let output_manager_state = OutputManagerState::new_with_xdg_output::<Core>(&dh);
    let data_device_state = DataDeviceState::new::<Core>(&dh);
    let xdg_decoration_state = XdgDecorationState::new::<Core>(&dh);
    let wlr_data_control_state = WlrDataControlState::new::<Core, _>(&dh, Some(&primary_selection_state), |_| true);
    let ext_data_control_state = ExtDataControlState::new::<Core, _>(&dh, Some(&primary_selection_state), |_| true);
    let xwayland_shell_state = XWaylandShellState::new::<Core>(&dh);
    // screen lockers (swaylock), as rwl; gamma (gammastep), on a TTY
    let session_lock_state = smithay::wayland::session_lock::SessionLockManagerState::new::<Core, _>(&dh, |_| true);
    // wp-fifo: SDL 3 programs use Wayland only when it is there (else X11, where SDL replaces a
    // window as it gives it OpenGL: it opened, went and opened again, the layout moving twice)
    let fifo_state = smithay::wayland::fifo::FifoManagerState::new::<Core>(&dh);
    dh.create_global::<Core, smithay::reexports::wayland_protocols_wlr::gamma_control::v1::server::zwlr_gamma_control_manager_v1::ZwlrGammaControlManagerV1, _>(
        1,
        gamma::GammaManagerData,
    );
    // (grim, as on rwl)
    dh.create_global::<Core, smithay::reexports::wayland_protocols_wlr::screencopy::v1::server::zwlr_screencopy_manager_v1::ZwlrScreencopyManagerV1, _>(
        3,
        screencopy::ScreencopyManagerData,
    );
    let mut seat_state = SeatState::new();
    let mut seat: Seat<Core> = seat_state.new_wl_seat(&dh, "axrwl");
    seat.add_keyboard(Default::default(), 200, 25).ok()?;
    seat.add_pointer();

    let socket = ListeningSocketSource::new_auto().ok()?;
    let socket_name = socket.socket_name().to_os_string();
    let handle = event_loop.handle();
    handle
        .insert_source(socket, |stream, _, core| {
            let _ = core.dh.insert_client(stream, Arc::new(ClientState::default()));
        })
        .ok()?;
    handle
        .insert_source(
            Generic::new(display, Interest::READ, smithay::reexports::calloop::Mode::Level),
            |_, display, core| {
                // SAFETY: the display is never dropped while the loop runs
                unsafe {
                    let _ = display.get_mut().dispatch_clients(core);
                }
                Ok(PostAction::Continue)
            },
        )
        .ok()?;

    Some(Core {
        start: std::time::Instant::now(),
        socket: socket_name,
        dh,
        space: Space::default(),
        signal: event_loop.get_signal(),
        compositor_state,
        xdg_shell_state,
        shm_state,
        _output_manager_state: output_manager_state,
        seat_state,
        data_device_state,
        _xdg_decoration_state: xdg_decoration_state,
        popups: PopupManager::default(),
        seat,
        output: None,
        windows: HashMap::new(),
        next_id: 1,
        events: VecDeque::new(),
        current: [0; 6],
        bindings: HashMap::new(),
        mod_tap: None,
        mod_bits: 0,
        passthrough: false,
        passthrough_keys: std::collections::HashSet::new(),
        borders: HashMap::new(),
        buttons: HashMap::new(),
        announced: std::collections::HashSet::new(),
        hovered: 0,
        pointer_under: None,
        grabbing: false,
        swallowed: None,
        headless: false,
        udev: None,
        dmabuf_state: DmabufState::new(),
        cursor_status: CursorImageStatus::default_named(),
        dnd_icon: None,
        cursor_images: HashMap::new(),
        cursor_hidden: false,
        cursor_active: Instant::now(),
        warping: false,
        wallpapers: wallpaper::Cache::default(),
        fx: effects::Fx::default(),
        ipc: ipc::Server::default(),
        lock: None,
        locked: false,
        lock_surfaces: Vec::new(),
        session_lock_state,
        gamma: HashMap::new(),
        gamma_ramps: HashMap::new(),
        hooks: hooks::Seen::default(),
        started_cmds: false,
        gate_since: HashMap::new(),
        _fifo_state: fifo_state,
        last_fifo: None,
        last_frame: None,
        frame_line: None,
        mon_tags: HashMap::new(),
        primary_selection_state,
        xdg_activation_state,
        _fractional_scale_state: fractional_scale_state,
        _cursor_shape_state: cursor_shape_state,
        _viewporter_state: viewporter_state,
        _toplevel_icon_state: toplevel_icon_state,
        _text_input_state: text_input_state,
        input_cfg: config::Input::default(),
        output_ids: HashMap::new(),
        reported: HashMap::new(),
        layer_shell_state,
        layer_focus: None,
        wm_focus: None,
        bar_out: None,
        pip: None,
        overview: None,
        overview_closing: None,
        overview_next: Vec::new(),
        bar_status: HashMap::new(),
        next_output: 1,
        pointer_output: 0,
        quit: false,
        _wlr_data_control_state: wlr_data_control_state,
        _ext_data_control_state: ext_data_control_state,
        modes: HashMap::new(),
        centred: HashMap::new(),
        wm_focus_id: 0,
        xwayland_shell_state,
        xwm: None,
        xdisplay: None,
        x11_or: Vec::new(),
        pending_screencopy_frames: Vec::new(),
    })
}

/// A `w` x `h` output named `name`. `transform` is `Flipped180` for the winit window: a GL
/// framebuffer's rows run bottom-up, so drawn unflipped the desktop shows upside down.
fn new_output(core: &mut Core, w: i32, h: i32, name: &str, transform: Transform, x: i32) -> Output {
    let mode = Mode { size: (w, h).into(), refresh: 60_000 };
    let output = Output::new(
        name.to_string(),
        PhysicalProperties {
            size: (0, 0).into(),
            subpixel: Subpixel::Unknown,
            make: "axrwl".into(),
            model: name.into(),
            serial_number: "0".into(),
        },
    );
    let _global = output.create_global::<Core>(&core.dh);
    output.change_current_state(Some(mode), Some(transform), None, Some((0, 0).into()));
    output.set_preferred(mode);
    core.space.map_output(&output, (x, 0));
    if core.output.is_none() {
        core.output = Some(output.clone());
    }
    core.report_output(&output);
    output
}

fn init_winit(event_loop: &mut EventLoop<'static, Core>, core: &mut Core) -> Option<()> {
    // (the reason it fails is printed: no display to open a window on, no EGL/OpenGL driver)
    let (mut backend, winit) = match winit::init::<GlesRenderer>() {
        Ok(x) => x,
        Err(e) => {
            eprintln!("axrwl: could not open a window (winit): {e}");
            return None;
        }
    };
    let size = backend.window_size();
    let output = new_output(core, size.w, size.h, "winit", Transform::Flipped180, 0);
    let mut damage = OutputDamageTracker::from_output(&output);
    let rounded_state = rounded::RoundedCornerState::init(backend.renderer());
    event_loop
        .handle()
        .insert_source(winit, move |event, _, core| match event {
            WinitEvent::Resized { size, .. } => {
                output.change_current_state(
                    Some(Mode { size, refresh: 60_000 }),
                    None,
                    None,
                    None,
                );
                core.report_output(&output);
            }
            WinitEvent::Input(event) => core.input(event),
            WinitEvent::Redraw => {
                // rwl's render gate (`hold_frame`): the window keeps its last frame meanwhile
                if core.hold_frame(&output) {
                    frame_callbacks(core, &output);
                    core.settle();
                    backend.window().request_redraw();
                    return;
                }
                let size = backend.window_size();
                let borders = core.border_elements((0, 0).into());
                let lsize = core.space.output_geometry(&output).map(|g| g.size).unwrap_or_default();
                let mon = core.output_id(&output);
                let tags = core.mon_tags.get(&mon).copied().unwrap_or(1);
                core.advance_fx();
                let zoom = core.fx.zoom(&core.input_cfg.effects);
                if let Ok((renderer, mut fb)) = backend.bind() {
                    let pointer = core.seat.get_pointer().map(|p| p.current_location()).unwrap_or_default();
                    let Core { space, windows, pip, overview, overview_closing, input_cfg, wallpapers, borders: rings, fx, pending_screencopy_frames, lock, locked, lock_surfaces, dnd_icon, .. } = &mut *core;
                    let round = (input_cfg.corner_radius > 0)
                        .then_some(scene::Round { shaders: &rounded_state, radius: input_cfg.corner_radius });
                    let elems = if *locked {
                        lock::scene(renderer, lock.as_ref(), lock_surfaces, &output, lsize)
                    } else {
                        // the drag icon on top (the host draws the pointer itself)
                        let mut elems = dnd_icon_elements(renderer, dnd_icon.as_ref(), pointer);
                        elems.extend(scene::screen_body(renderer, space, windows, pip.as_ref(), overview.as_ref().or(overview_closing.as_ref()), input_cfg, &output, lsize, round, fx, |renderer, round| match round {
                            Some(r) => border_rings(rings, windows, space, renderer, r, (0, 0).into(), fx),
                            None => borders.into_iter().map(scene::ScreenElement::Solid).collect(),
                        }));
                        elems.extend(
                            wallpaper::element(renderer, &input_cfg.wallpaper, wallpapers, tags, lsize)
                                .map(scene::ScreenElement::Memory),
                        );
                        elems
                    };
                    let bg = if *locked { [0.0, 0.0, 0.0, 1.0] } else { input_cfg.fullscreen_bg };
                    // the scale (a monitor rule) and rwl's startup zoom, as one rescale
                    let _ = match scene::rescale(zoom, output.current_scale().fractional_scale(), lsize) {
                        Some((origin, k)) => {
                            let scaled: Vec<_> = elems
                                .into_iter()
                                .map(|e| RescaleRenderElement::from_element(e, origin, k))
                                .collect();
                            damage.render_output(renderer, &mut fb, 0, &scaled, bg).map(|_| ())
                        }
                        None => damage.render_output(renderer, &mut fb, 0, &elems, bg).map(|_| ()),
                    };
                    // screenshots of the window's output (grim inside it), from the frame drawn
                    // (none while locked)
                    if *locked {
                        screencopy::fail_screencopy_frames(&output, pending_screencopy_frames);
                    } else {
                        screencopy::submit_screencopy_frames(
                            renderer,
                            &fb,
                            &output,
                            pending_screencopy_frames,
                            smithay::utils::Clock::<smithay::utils::Monotonic>::new().now(),
                        );
                    }
                }
                let _ = backend.submit(Some(&[Rectangle::from_size(size)]));
                let elapsed = monotonic();
                core.space.elements().for_each(|w| {
                    w.send_frame(&output, elapsed, Some(Duration::ZERO), |_, _| Some(output.clone()));
                });
                layer_frames(&output, elapsed);
                lock::frames(&core.lock_surfaces, &output, elapsed);
                core.settle();
                backend.window().request_redraw();
            }
            WinitEvent::CloseRequested => {
                core.quit = true;
                core.push(5, [0; 4]);
            }
            _ => {}
        })
        .ok()?;
    Some(())
}

// ─── the C interface ────────────────────────────────────────────────────────────────────────────

fn with<R>(default: R, f: impl FnOnce(&mut EventLoop<'static, Core>, &mut Core) -> R) -> R {
    CORE.with(|c| match c.borrow_mut().as_mut() {
        Some((ev, core)) => f(ev, core),
        None => default,
    })
}

/// Starts the compositor: headless (`headless` = 1, a virtual output of `w` × `h`) or in a winit
/// window. Points `WAYLAND_DISPLAY` at its socket, so the programs it spawns connect to it.
/// Returns 1, or 0 when it could not start.
#[unsafe(no_mangle)]
pub extern "C" fn axrwl_init(headless: i64, w: i64, h: i64) -> i64 {
    let mut event_loop = match EventLoop::<Core>::try_new() {
        Ok(l) => l,
        Err(e) => {
            eprintln!("axrwl: the event loop did not start: {e}");
            return 0;
        }
    };
    let display = match Display::<Core>::new() {
        Ok(d) => d,
        Err(e) => {
            eprintln!("axrwl: the Wayland display did not start: {e}");
            return 0;
        }
    };
    let Some(mut core) = new_core(&mut event_loop, display) else {
        eprintln!("axrwl: no Wayland socket for the clients (XDG_RUNTIME_DIR unset or not writable?)");
        return 0;
    };
    wallpaper::init(&event_loop.handle(), &mut core);
    // headless (the tests); in a window when started inside a desktop (WAYLAND_DISPLAY or
    // DISPLAY set); else the session itself, on a TTY
    let env = |k: &str| std::env::var_os(k).is_some_and(|v| !v.is_empty());
    core.headless = headless == 1;
    if headless == 1 {
        // AXRWL_HEADLESS_OUTPUTS=N: N screens side by side (to test several monitors)
        let n = std::env::var("AXRWL_HEADLESS_OUTPUTS")
            .ok()
            .and_then(|v| v.parse::<i32>().ok())
            .unwrap_or(1)
            .clamp(1, 8);
        for i in 0..n {
            let name = format!("headless-{}", i + 1);
            new_output(&mut core, w as i32, h as i32, &name, Transform::Normal, i * w as i32);
        }
    } else if env("WAYLAND_DISPLAY") || env("DISPLAY") {
        if init_winit(&mut event_loop, &mut core).is_none() {
            return 0;
        }
    } else if udev::init(&mut event_loop, &mut core).is_none() {
        return 0;
    }
    // X11 programs, through XWayland (not in the tests, unless AXRWL_HEADLESS_XWAYLAND=1)
    if headless != 1 || std::env::var("AXRWL_HEADLESS_XWAYLAND").is_ok_and(|v| v == "1") {
        start_xwayland(&mut event_loop, &mut core);
        // (as rwl: the programs started at once — auto_spawn, a terminal — should get DISPLAY;
        // XWayland is ready a few hundred milliseconds on; waited for 3 seconds at most)
        let until = std::time::Instant::now() + Duration::from_secs(3);
        while core.xdisplay.is_none() && core.xwm.is_none() && std::time::Instant::now() < until {
            if event_loop.dispatch(Some(Duration::from_millis(20)), &mut core).is_err() {
                break;
            }
            // (XWayland is a client: it is ready only once our replies reach it; the screens
            // drawn meanwhile — the wallpaper)
            core.settle();
        }
    }
    // SAFETY: set before any thread of ours reads the environment; the Axion program is single-
    // threaded at this point (its scheduler is not running). The programs started from here
    // inherit them (rwl's configure_child): a Wayland session — on a TTY logind says `tty`, and
    // Electron and Qt programs then look for an X server — and the desktop's name (portals)
    unsafe {
        std::env::set_var("WAYLAND_DISPLAY", &core.socket);
        std::env::set_var("XDG_SESSION_TYPE", "wayland");
        std::env::set_var("XDG_CURRENT_DESKTOP", "rwl");
        std::env::remove_var("DISPLAY");
    }
    // rwl's command socket (`axrwl msg`)
    ipc::register(&event_loop.handle(), &mut core);
    CORE.with(|c| *c.borrow_mut() = Some((event_loop, core)));
    1
}

/// One round of the event loop, waiting up to `timeout_ms` for something to happen. Returns the
/// number of events queued for the window manager.
#[unsafe(no_mangle)]
pub extern "C" fn axrwl_dispatch(timeout_ms: i64) -> i64 {
    with(0, |ev, core| {
        let _ = ev.dispatch(Some(Duration::from_millis(timeout_ms.max(0) as u64)), core);
        core.settle();
        core.events.len() as i64
    })
}

/// The next event's kind (0: none left); its arguments are read with `axrwl_ev`:
/// 1 a window opened (id), 2 one closed (id), 3 a bound key (binding), 4 the output's size (w, h),
/// 5 quit, 6 a click on a window (id), 7 the pointer entered a window (id), 8 Mod + a button on a
/// window started a grab (id, button 1 left / 3 right, x, y), 9 the pointer moved during it (x, y),
/// 10 the grab ended, 11 a bound button (binding), 12 —, 13 a screen went (id), 14 the pointer
/// moved onto another screen (id), 15 the overview's pick (id), 17 an activation (id, allowed),
/// 18 a fullscreen request (id, on), 20 a Lua hook's action on a window (code, id, argument), 21
/// a key while the overview is open (keysym, the window under the pointer or 0), 22 a command
/// line (`axrwl msg`, a Lua hook: its text from `axrwl_command_text`). Event 4 is a
/// screen's place: (id, x, y, width, height, screen height).
#[unsafe(no_mangle)]
pub extern "C" fn axrwl_next_event() -> i64 {
    with(0, |_, core| match core.events.pop_front() {
        Some((kind, args)) => {
            core.current = args;
            kind
        }
        None => 0,
    })
}

/// Argument `i` (0–3) of the event `axrwl_next_event` returned last.
#[unsafe(no_mangle)]
pub extern "C" fn axrwl_ev(i: i64) -> i64 {
    with(0, |_, core| core.current.get(i as usize).copied().unwrap_or(0))
}

/// An event as axrwl reads it: an Axion `foreign struct Event` (its kind, 0 when none is
/// queued, and its arguments).
#[repr(C)]
pub struct EventC {
    kind: i64,
    args: [i64; 6],
}

/// The next queued event, written to `out` (kind 0: none). axrwl imports it with a struct
/// result (`coreEvent :: Event`): the compiler hands over a zeroed struct and reads it back.
///
/// # Safety
/// `out` must point to a writable `EventC`.
#[unsafe(no_mangle)]
pub unsafe extern "C" fn axrwl_event(out: *mut EventC) -> i64 {
    let (kind, args) = with((0, [0; 6]), |_, core| match core.events.pop_front() {
        Some((kind, args)) => {
            core.current = args;
            (kind, args)
        }
        None => (0, [0; 6]),
    });
    if !out.is_null() {
        // SAFETY: the caller passes a writable `EventC`
        unsafe { out.write(EventC { kind, args }) };
    }
    kind
}

/// Takes the key `keysym` with modifiers `mods` for the window manager: pressing it is reported
/// as event 3 with `binding`, and the focused client does not see it.
#[unsafe(no_mangle)]
pub extern "C" fn axrwl_bind_key(mods: i64, keysym: i64, binding: i64) -> i64 {
    // SAFETY: an empty pattern
    unsafe { axrwl_bind_key_app(mods, keysym, binding, c"".as_ptr()) }
}

/// `axrwl_bind_key` for the windows whose app id contains `app` ("" every window). Of several
/// bindings of a combination for the same pattern the first wins (as rwl).
///
/// # Safety
/// `app` must be a NUL-terminated string (an Axion `String` is).
#[unsafe(no_mangle)]
pub unsafe extern "C" fn axrwl_bind_key_app(mods: i64, keysym: i64, binding: i64, app: *const c_char) -> i64 {
    // SAFETY: the caller passes a NUL-terminated string
    let app = if app.is_null() { String::new() } else { unsafe { CStr::from_ptr(app) }.to_string_lossy().into_owned() };
    with(0, |_, core| {
        let l = core.bindings.entry((mods as u32, keysym as u32)).or_default();
        if !l.iter().any(|(p, _)| *p == app) {
            l.push((app, binding));
        }
        0
    })
}

/// Places window `id` at (`x`, `y`) with size `w` × `h`, tiled (`axrwl_place` mode 0).
#[unsafe(no_mangle)]
pub extern "C" fn axrwl_set_geometry(id: i64, x: i64, y: i64, w: i64, h: i64) -> i64 {
    axrwl_place(id, x, y, w, h, 0)
}

/// Places window `id` (as rwl's arrange): `mode` 0 tiled at (`x`, `y`) `w` × `h` (told it is
/// tiled: no shadows or rounded corners of its own, a terminal fills the size exactly), 1
/// floating there at that size, 2 floating at the size it chooses, centred in that rectangle
/// (again as its size changes), 3 fullscreen there.
#[unsafe(no_mangle)]
pub extern "C" fn axrwl_place(id: i64, x: i64, y: i64, w: i64, h: i64, mode: i64) -> i64 {
    with(0, |_, core| {
        let Some(window) = core.windows.get(&id).cloned() else {
            return 0;
        };
        let rect = Rectangle::new((x as i32, y as i32).into(), (w as i32, h as i32).into());
        let was = core.space.element_location(&window);
        core.fx.placing(id, was, rect, window.geometry().size.w > 0);
        core.modes.insert(id, mode);
        if mode == 2 {
            core.centred.insert(id, rect);
        } else {
            core.centred.remove(&id);
            core.space.map_element(window.clone(), rect.loc, false);
        }
        if let Some(t) = window.toplevel() {
            t.with_pending_state(|s| {
                s.size = if mode == 2 { None } else { Some(rect.size) };
                for st in [
                    xdg_toplevel::State::TiledLeft,
                    xdg_toplevel::State::TiledRight,
                    xdg_toplevel::State::TiledTop,
                    xdg_toplevel::State::TiledBottom,
                ] {
                    if mode == 0 {
                        s.states.set(st);
                    } else {
                        s.states.unset(st);
                    }
                }
                if mode == 3 {
                    s.states.set(xdg_toplevel::State::Fullscreen);
                } else {
                    s.states.unset(xdg_toplevel::State::Fullscreen);
                }
            });
            if t.is_initial_configure_sent() {
                t.send_pending_configure();
            } else {
                t.send_configure();
            }
        }
        if let Some(xs) = window.x11_surface() {
            let _ = xs.set_fullscreen(mode == 3);
            if mode != 2 && xs.geometry() != rect {
                let _ = xs.configure(rect);
            }
        }
        if mode == 2 {
            core.centre(id);
        }
        // the scale of the screen it is on (a monitor rule's), for a client drawing at it
        let centre = Point::<f64, Logical>::from((rect.loc.x as f64 + rect.size.w as f64 / 2.0, rect.loc.y as f64 + rect.size.h as f64 / 2.0));
        if let (Some(o), Some(surface)) = (core.space.output_under(centre).next().cloned(), surface_of(&window)) {
            let scale = o.current_scale().fractional_scale();
            with_states(&surface, |states| with_fractional_scale(states, |fs| fs.set_preferred_scale(scale)));
        }
        // (placing maps the window on top: floating ones put back above it before any frame)
        core.restack();
        1
    })
}

/// Hides window `id` (off every screen), its size and state kept.
#[unsafe(no_mangle)]
pub extern "C" fn axrwl_hide(id: i64) -> i64 {
    with(0, |_, core| {
        let Some(window) = core.windows.get(&id).cloned() else { return 0 };
        core.centred.remove(&id);
        core.fx.hiding(id, &window, core.space.element_location(&window));
        if core.space.element_location(&window).is_none_or(|l| l.x > -50_000) {
            core.space.map_element(window, (-100_000, -100_000), false);
        }
        core.restack();
        1
    })
}

/// Whether window `id` asks to float (rwl's): a dialog, or a window of a fixed size (1 yes).
#[unsafe(no_mangle)]
pub extern "C" fn axrwl_wants_float(id: i64) -> i64 {
    with(0, |_, core| i64::from(core.windows.get(&id).is_some_and(wants_float)))
}

/// Draws a border `width` pixels wide around window `id`, outside its geometry, in `rgba`
/// (0xRRGGBBAA); width 0: none.
#[unsafe(no_mangle)]
pub extern "C" fn axrwl_set_border(id: i64, width: i64, rgba: i64) -> i64 {
    with(0, |_, core| {
        if !core.windows.contains_key(&id) {
            return 0;
        }
        let c = |shift: u32| ((rgba >> shift) & 0xff) as f32 / 255.0;
        // as rwl hands it to the renderer: straight, not premultiplied (the ring shader
        // premultiplies; a strip draws 0x99999955 as a light grey, rwl's unfocused border)
        let color = [c(24), c(16), c(8), c(0)];
        let b = core.borders.entry(id).or_insert_with(|| Border {
            width: 0,
            color,
            sides: Default::default(),
            ring: smithay::backend::renderer::element::Id::new(),
        });
        b.width = width.max(0) as i32;
        b.color = color;
        1
    })
}

/// The width of window `id`'s border (0: none), for the window manager's test reports.
#[unsafe(no_mangle)]
pub extern "C" fn axrwl_border(id: i64) -> i64 {
    with(0, |_, core| core.borders.get(&id).map_or(0, |b| i64::from(b.width)))
}

/// Takes mouse button `button` (an evdev code: 0x110 left, 0x111 right, 0x112 middle, 0x113
/// side, …) with modifiers `mods` for the window manager: binding -1 starts a move grab and -2 a
/// resize grab on the window under the pointer (events 8, 9, 10), any other is reported as event
/// 11. The first binding of a combination wins.
#[unsafe(no_mangle)]
pub extern "C" fn axrwl_bind_button(mods: i64, button: i64, binding: i64) -> i64 {
    // SAFETY: an empty pattern
    unsafe { axrwl_bind_button_app(mods, button, binding, c"".as_ptr()) }
}

/// `axrwl_bind_button` for the windows whose app id contains `app` ("" every window).
///
/// # Safety
/// `app` must be a NUL-terminated string (an Axion `String` is).
#[unsafe(no_mangle)]
pub unsafe extern "C" fn axrwl_bind_button_app(mods: i64, button: i64, binding: i64, app: *const c_char) -> i64 {
    // SAFETY: the caller passes a NUL-terminated string
    let app = if app.is_null() { String::new() } else { unsafe { CStr::from_ptr(app) }.to_string_lossy().into_owned() };
    with(0, |_, core| {
        let l = core.buttons.entry((mods as u32, button as u32)).or_default();
        if !l.iter().any(|(p, _)| *p == app) {
            l.push((app, binding));
        }
        1
    })
}

/// The binding a key would trigger now — the same choice as a press: the focused window's app,
/// then a binding for every window; in passthrough only the toggle (0: none, the key would go to
/// the window). For the window manager's tests.
#[unsafe(no_mangle)]
pub extern "C" fn axrwl_lookup_key(mods: i64, keysym: i64) -> i64 {
    with(0, |_, core| {
        let app = core.focused_app();
        match core.bindings.get(&(mods as u32, keysym as u32)).and_then(|l| pick_binding(l, &app)) {
            Some(b) if core.passthrough && !core.passthrough_keys.contains(&b) => 0,
            Some(b) => b,
            None => 0,
        }
    })
}

/// Passthrough on (1) or off (0): every key goes to the window but the passthrough keys.
#[unsafe(no_mangle)]
pub extern "C" fn axrwl_set_passthrough(on: i64) -> i64 {
    with(0, |_, core| {
        core.passthrough = on != 0;
        1
    })
}

/// Binding `binding` (the passthrough toggle) is still taken in passthrough.
#[unsafe(no_mangle)]
pub extern "C" fn axrwl_passthrough_key(binding: i64) -> i64 {
    with(0, |_, core| {
        core.passthrough_keys.insert(binding);
        1
    })
}

/// Taps the keys named in `names` into the focused window (rwl's `keyaction`).
///
/// # Safety
/// `names` must be a NUL-terminated string (an Axion `String` is).
#[unsafe(no_mangle)]
pub unsafe extern "C" fn axrwl_send_keys(names: *const c_char) -> i64 {
    if names.is_null() {
        return 0;
    }
    // SAFETY: the caller passes a NUL-terminated string
    let names = unsafe { CStr::from_ptr(names) }.to_string_lossy().into_owned();
    with(0, |_, core| {
        core.send_keys(&names);
        1
    })
}

/// Moves the pointer to (`x`, `y`) in the space (rwl's warp: onto the monitor focused).
#[unsafe(no_mangle)]
pub extern "C" fn axrwl_warp(x: i64, y: i64) -> i64 {
    with(0, |_, core| {
        let pos: Point<f64, Logical> = (x as f64, y as f64).into();
        if let Some(p) = core.seat.get_pointer() {
            p.set_location(pos);
        }
        core.cursor_activity();
        core.warping = true;
        core.pointer_to(pos, input_time());
        core.warping = false;
        1
    })
}

/// The bar's status of screen `mon` (rwl's status lines, written to the bar): the window
/// focused there (its title and app id; 0 none) and whether it is fullscreen / floating, the
/// screen selected or not, its tags (occupied, viewed, the focused window's, urgent) and its
/// layout's symbol. Written only when it changed.
///
/// # Safety
/// `layout` must be a NUL-terminated string (an Axion `String` is).
#[unsafe(no_mangle)]
#[allow(clippy::too_many_arguments)]
pub unsafe extern "C" fn axrwl_bar_status(
    mon: i64,
    win: i64,
    fullscreen: i64,
    floating: i64,
    selmon: i64,
    occupied: i64,
    viewed: i64,
    win_tags: i64,
    urgent: i64,
    layout: *const c_char,
) -> i64 {
    let layout = if layout.is_null() {
        String::new()
    } else {
        // SAFETY: the caller passes a NUL-terminated string
        unsafe { CStr::from_ptr(layout) }.to_string_lossy().into_owned()
    };
    with(0, |_, core| {
        // (each screen's view also picks its wallpaper)
        core.mon_tags.insert(mon, viewed);
        let Some(name) = core.output_ids.iter().find(|(_, id)| **id == mon).map(|(n, _)| n.clone()) else {
            return 0;
        };
        let (app, title) = core.windows.get(&win).map(app_and_title).unwrap_or_default();
        let text = format!(
            "{name} title {title}\n{name} appid {app}\n{name} fullscreen {fullscreen}\n{name} floating {floating}\n{name} selmon {selmon}\n{name} tags {occupied} {viewed} {win_tags} {urgent}\n{name} layout {layout}\n"
        );
        // (`axrwl msg status`, `subscribe`, `watch` read it too)
        core.ipc.mons.insert(mon, ipc::Mon { text: text.clone(), selected: selmon != 0, viewed, occupied, layout: layout.clone() });
        if core.bar_out.is_none() {
            return 0;
        }
        if core.bar_status.get(&mon) == Some(&text) {
            return 1;
        }
        let ok = core.bar_out.as_mut().is_some_and(|w| {
            use std::io::Write as _;
            w.write_all(text.as_bytes()).and_then(|()| w.flush()).is_ok()
        });
        core.bar_status.insert(mon, text);
        i64::from(ok)
    })
}

/// Window `id` as the window manager has it (for `axrwl msg clients`, `info`, `watch`): its
/// monitor, tags, and whether floating, fullscreen, urgent (1 yes).
#[unsafe(no_mangle)]
pub extern "C" fn axrwl_client_state(id: i64, mon: i64, tags: i64, floating: i64, fullscreen: i64, urgent: i64) -> i64 {
    with(0, |_, core| {
        if !core.windows.contains_key(&id) {
            return 0;
        }
        let c = ipc::Client { mon, tags, floating: floating != 0, fullscreen: fullscreen != 0, urgent: urgent != 0 };
        core.ipc.clients.insert(id, c);
        1
    })
}

/// The command line of the event 22 being handled (each call takes the next one, in order): the
/// window manager reads it as a `String` (a C string the core keeps until the next call).
#[unsafe(no_mangle)]
pub extern "C" fn axrwl_command_text() -> *const c_char {
    with(std::ptr::null(), |_, core| {
        let line = core.ipc.lines.pop_front().unwrap_or_default();
        core.ipc.line = std::ffi::CString::new(line.replace('\0', " ")).unwrap_or_default();
        core.ipc.line.as_ptr()
    })
}

/// The id of the screen named `name` (0: none).
///
/// # Safety
/// `name` must be a NUL-terminated string (an Axion `String` is).
#[unsafe(no_mangle)]
pub unsafe extern "C" fn axrwl_output_id(name: *const c_char) -> i64 {
    if name.is_null() {
        return 0;
    }
    // SAFETY: the caller passes a NUL-terminated string
    let name = unsafe { CStr::from_ptr(name) }.to_string_lossy().into_owned();
    with(0, |_, core| core.output_ids.get(&name).copied().unwrap_or(0))
}

/// Monitor `mon`'s view changes from tags `old` to `new` (rwl's tag transition): the windows the
/// window manager hides and places on it before this round of events ends slide out and in.
#[unsafe(no_mangle)]
pub extern "C" fn axrwl_tag_switch(mon: i64, old: i64, new: i64) -> i64 {
    with(0, |_, core| {
        let Some(name) = core.output_ids.iter().find(|(_, id)| **id == mon).map(|(n, _)| n.clone()) else { return 0 };
        let Some(geo) = core.space.outputs().find(|o| o.name() == name).and_then(|o| core.space.output_geometry(o)) else {
            return 0;
        };
        core.fx.tag_switch(&core.input_cfg.effects, geo, old, new);
        1
    })
}

/// `axrwl msg ARGS…` (rwl's `rwl msg`; `args` one per line): sent to the running axrwl; the exit
/// status. Needs no compositor here.
///
/// # Safety
/// `args` must be a NUL-terminated string (an Axion `String` is).
#[unsafe(no_mangle)]
pub unsafe extern "C" fn axrwl_msg(args: *const c_char) -> i64 {
    if args.is_null() {
        return 1;
    }
    // SAFETY: the caller passes a NUL-terminated string
    let text = unsafe { CStr::from_ptr(args) }.to_string_lossy().into_owned();
    let args: Vec<String> = text.lines().map(str::to_owned).collect();
    ipc::run(&args)
}

/// Picture-in-picture of window `id` on monitor `mon` (rwl's toggle_pip): on, or off when it is.
#[unsafe(no_mangle)]
pub extern "C" fn axrwl_pip_toggle(id: i64, mon: i64) -> i64 {
    with(0, |_, core| {
        if core.pip.take().is_some() || id == 0 {
            return 0;
        }
        let Some(output) = core.output_by_id(mon) else { return 0 };
        if !core.windows.contains_key(&id) {
            return 0;
        }
        let corner = core.input_cfg.pip.corner;
        core.pip = Some(scene::Pip::new(id, output, corner));
        1
    })
}

/// The pip to the next corner, clockwise (rwl's move_pip).
#[unsafe(no_mangle)]
pub extern "C" fn axrwl_pip_move() -> i64 {
    with(0, |_, core| {
        if let Some(p) = core.pip.as_mut() {
            p.next_corner();
        }
        1
    })
}

/// Window `id` goes in the next overview, in this order, in the cell `x`,`y` `w` x `h` (global
/// coordinates) labelled `hint`: the window manager lays out the grid and picks the hints.
///
/// # Safety
/// `hint` must be a NUL-terminated string (an Axion `String` is).
#[unsafe(no_mangle)]
pub unsafe extern "C" fn axrwl_overview_add(id: i64, x: i64, y: i64, w: i64, h: i64, hint: *const c_char) -> i64 {
    let hint = if hint.is_null() {
        String::new()
    } else {
        // SAFETY: the caller passes a NUL-terminated string
        unsafe { CStr::from_ptr(hint) }.to_string_lossy().into_owned()
    };
    with(0, |_, core| {
        core.overview_next.push(scene::CellSpec { window: id, x, y, w, h, hint });
        1
    })
}

/// The overview (rwl's) of the cells given on monitor `mon`, or closed when it is open (1 open,
/// 0 closed). A click picks a window (event 15, the overview closed); keys go to the window
/// manager (event 21), which shows what is typed and selected (`axrwl_overview_show`) and closes
/// it (`axrwl_overview_close`).
#[unsafe(no_mangle)]
pub extern "C" fn axrwl_overview_toggle(mon: i64) -> i64 {
    with(0, |_, core| {
        let cells = std::mem::take(&mut core.overview_next);
        if core.close_overview() {
            return 0;
        }
        let Some(output) = core.output_by_id(mon) else { return 0 };
        let origin = core.space.output_geometry(&output).map_or((0, 0).into(), |g| g.loc);
        // where each window is on that screen, for the zoom (rwl's); one not shown there zooms
        // from its own cell
        let from: Vec<Option<Rectangle<i32, Logical>>> = cells
            .iter()
            .map(|c| {
                let w = core.windows.get(&c.window)?;
                if !core.space.outputs_for_element(w).contains(&output) {
                    return None;
                }
                let g = core.space.element_geometry(w)?;
                Some(Rectangle::new(g.loc - origin, g.size))
            })
            .collect();
        core.overview_closing = None;
        core.overview = scene::Overview::new(cells, &from, origin, output, core.input_cfg.overview.anim_ms);
        i64::from(core.overview.is_some())
    })
}

/// What the overview shows typed (its hint highlighted while it matches) and the cell selected
/// (-1: none; a selection takes the highlight from the pointer's cell).
///
/// # Safety
/// `typed` must be a NUL-terminated string (an Axion `String` is).
#[unsafe(no_mangle)]
pub unsafe extern "C" fn axrwl_overview_show(typed: *const c_char, selected: i64) -> i64 {
    let typed = if typed.is_null() {
        String::new()
    } else {
        // SAFETY: the caller passes a NUL-terminated string
        unsafe { CStr::from_ptr(typed) }.to_string_lossy().into_owned()
    };
    with(0, |_, core| {
        let Some(ov) = core.overview.as_mut() else { return 0 };
        let sel = usize::try_from(selected).ok().filter(|&i| i < ov.cells.len());
        if sel.is_some() && sel != ov.selected {
            ov.hovered = None;
        }
        ov.selected = sel;
        ov.typed = typed;
        ov.changed();
        1
    })
}

/// The overview closed (1 if it was open).
#[unsafe(no_mangle)]
pub extern "C" fn axrwl_overview_close() -> i64 {
    with(0, |_, core| i64::from(core.close_overview()))
}

/// A key typed while the overview is open (for the window manager's tests).
#[unsafe(no_mangle)]
pub extern "C" fn axrwl_overview_key(sym: i64) -> i64 {
    with(0, |_, core| {
        core.overview_key(sym as u32);
        1
    })
}

/// A command to the bar (rwl's: `all toggle-visibility`, `selected prompt`, …).
///
/// # Safety
/// `cmd` must be a NUL-terminated string (an Axion `String` is).
#[unsafe(no_mangle)]
pub unsafe extern "C" fn axrwl_bar_command(cmd: *const c_char) -> i64 {
    if cmd.is_null() {
        return 0;
    }
    // SAFETY: the caller passes a NUL-terminated string
    let cmd = unsafe { CStr::from_ptr(cmd) }.to_string_lossy().into_owned();
    bar::send_bar_command(&cmd);
    1
}

/// Starts rwl's bar with the config's `bar` settings, once, when the config has a `bar` table
/// (not headless: the tests have none).
fn start_bar(core: &mut Core) {
    if core.bar_out.is_some() || core.headless {
        return;
    }
    let Some(settings) = config::get().bar.clone() else { return };
    match std::io::pipe() {
        Ok((reader, writer)) => {
            core.bar_out = Some(writer);
            let socket = core.socket.to_string_lossy().into_owned();
            bar::start(reader, settings, socket, std::sync::Arc::new(std::sync::atomic::AtomicBool::new(false)), None);
        }
        Err(e) => eprintln!("axrwl: no pipe for the bar: {e}"),
    }
}

/// Switches to virtual terminal `vt` (rwl's `chvt`; only on a TTY).
#[unsafe(no_mangle)]
pub extern "C" fn axrwl_chvt(vt: i64) -> i64 {
    with(0, |_, core| {
        udev::change_vt(core, vt as i32);
        1
    })
}

/// Forgets every key and button binding (before the window manager binds a reloaded config).
#[unsafe(no_mangle)]
pub extern "C" fn axrwl_clear_bindings() -> i64 {
    with(0, |_, core| {
        core.bindings.clear();
        core.buttons.clear();
        core.passthrough_keys.clear();
        1
    })
}

/// Whether window `id`'s app id (`what` 0) or title (`what` 1) contains `pattern` (rwl's rules).
///
/// # Safety
/// `pattern` must be a NUL-terminated string (an Axion `String` is).
#[unsafe(no_mangle)]
pub unsafe extern "C" fn axrwl_matches(id: i64, what: i64, pattern: *const c_char) -> i64 {
    if pattern.is_null() {
        return 0;
    }
    // SAFETY: the caller passes a NUL-terminated string
    let pattern = unsafe { CStr::from_ptr(pattern) }.to_string_lossy().into_owned();
    with(0, |_, core| {
        let Some(w) = core.windows.get(&id) else {
            return 0;
        };
        let (app, title) = app_and_title(w);
        let field = if what == 0 { app } else { title };
        i64::from(field.contains(&pattern))
    })
}

/// Runs the rwl config `path` (Lua 5.4: `dofile`, locals, helpers all work) and writes what the
/// window manager reads of it to `out`, one item per line, fields separated by tabs (a command
/// last, shell-quoted): `set NAME INT`, `layout KIND`, `key MODS KEYSYM ACTION ARG [CMD]`,
/// `button MODS CODE ACTION ARG`, `rule id|title PATTERN TAGS SWITCH FLOATING`, `autospawn TAG
/// CMD`. Returns the number of lines, or -1 (the reason on stderr).
///
/// # Safety
/// `path` and `out` must be NUL-terminated strings (Axion `String`s are).
#[unsafe(no_mangle)]
pub unsafe extern "C" fn axrwl_load_config(path: *const c_char, out: *const c_char) -> i64 {
    if path.is_null() || out.is_null() {
        return -1;
    }
    // SAFETY: the caller passes NUL-terminated strings
    let (path, out) = unsafe {
        (
            CStr::from_ptr(path).to_string_lossy().into_owned(),
            CStr::from_ptr(out).to_string_lossy().into_owned(),
        )
    };
    match config::dump(&path) {
        Ok((text, input, lua)) => match std::fs::write(&out, &text) {
            Ok(()) => {
                hooks::install(lua, input.layouts.clone());
                with(0, |_, core| {
                    core.input_cfg = input;
                    core.apply_input_config();
                    apply_monitor_rules(core);
                    start_bar(core);
                    // rwl's startup_cmds: once, after the bar (not again on a reload)
                    if !core.started_cmds {
                        core.started_cmds = true;
                        for c in core.input_cfg.startup_cmds.clone() {
                            spawn(core, &c);
                        }
                    }
                    wallpaper::preload(core);
                    0
                });
                text.lines().count() as i64
            }
            Err(e) => {
                eprintln!("axrwl: could not write {out}: {e}");
                -1
            }
        },
        Err(e) => {
            eprintln!("axrwl: config {path}: {e}");
            // (the hooks of the config loaded before, if any, are told)
            with((), |_, core| hooks::config_error(core, &format!("{path}: {e}")));
            -1
        }
    }
}

/// rwl's `monitor_rules` on the screens (after a config load; a screen found later gets its
/// rule as it comes, `place_output`): each one's scale and rotation, then the places — the
/// screens a rule puts at x, y first, then the others right of them, left to right as they were.
fn apply_monitor_rules(core: &mut Core) {
    let mut outputs: Vec<Output> = core.space.outputs().cloned().collect();
    outputs.sort_by_key(|o| core.space.output_geometry(o).map_or(0, |g| g.loc.x));
    for o in &outputs {
        core.space.unmap_output(o);
    }
    let fixed = |o: &Output| config::rule_for(&core.input_cfg.monitor_rules, &o.name()).is_some_and(|r| r.x >= 0 && r.y >= 0);
    let (first, rest): (Vec<Output>, Vec<Output>) = outputs.into_iter().partition(|o| fixed(o));
    for o in first.iter().chain(rest.iter()) {
        place_output(core, o);
    }
    core.layers_changed();
    udev::apply_vrr(core);
}

/// A screen given its rule's scale and rotation (not the window's own screen: its rotation is
/// GL's) and put at the rule's place, else right of the screens placed.
fn place_output(core: &mut Core, output: &Output) {
    let rule = config::rule_for(&core.input_cfg.monitor_rules, &output.name()).cloned();
    let windowed = output.name() == "winit";
    if let Some(r) = &rule {
        let transform = (!windowed).then_some(r.transform);
        output.change_current_state(None, transform, Some(smithay::output::Scale::Fractional(r.scale)), None);
    }
    let loc = match rule.filter(|r| r.x >= 0 && r.y >= 0) {
        Some(r) => Point::from((r.x, r.y)),
        None => {
            let x = core
                .space
                .outputs()
                .filter(|o| *o != output)
                .filter_map(|o| core.space.output_geometry(o))
                .map(|g| g.loc.x + g.size.w)
                .max()
                .unwrap_or(0);
            Point::from((x, 0))
        }
    };
    output.change_current_state(None, None, None, Some(loc));
    core.space.map_output(output, loc);
    core.report_output(output);
}

/// Monitor `mon`'s rule for the window manager: 0 its master width (percent), 1 its master
/// count, 2 its layout's index; -1 when the config has no rules.
#[unsafe(no_mangle)]
pub extern "C" fn axrwl_mon_rule(mon: i64, field: i64) -> i64 {
    with(-1, |_, core| {
        let Some(o) = core.output_by_id(mon) else { return -1 };
        let Some(r) = config::rule_for(&core.input_cfg.monitor_rules, &o.name()) else { return -1 };
        match field {
            0 => (r.mfact * 100.0).round() as i64,
            1 => r.nmaster,
            2 => r.layout,
            _ => -1,
        }
    })
}

/// Window `id` taken in by the window manager, its rules applied — on monitor `mon`, its
/// `tags`, floating or not: rwl's `on_window_open` hook runs now (its actions come back as
/// events this same round).
#[unsafe(no_mangle)]
pub extern "C" fn axrwl_window_opened(id: i64, mon: i64, tags: i64, floating: i64) -> i64 {
    with(0, |_, core| {
        if !core.windows.contains_key(&id) {
            return 0;
        }
        let c = ipc::Client { mon, tags, floating: floating != 0, fullscreen: false, urgent: false };
        core.ipc.clients.insert(id, c);
        hooks::window_open(core, id, c);
        1
    })
}

/// rwl's screen locker (the `lock` action).
#[unsafe(no_mangle)]
pub extern "C" fn axrwl_lock() -> i64 {
    with(0, |_, core| {
        lock::lock(core);
        1
    })
}

/// The tests' `lockkey=SYM`: a key pressed during the native lock (its keysym; a printable one
/// types its character).
#[unsafe(no_mangle)]
pub extern "C" fn axrwl_test_lock_key(sym: i64) -> i64 {
    with(0, |_, core| {
        let ch = char::from_u32(sym as u32).filter(|c| (' '..='~').contains(c));
        lock::key(core, sym as u32, ch);
        1
    })
}

/// The keyboard's locks and their lights, for the tests: 1 Caps Lock, 2 Num Lock locked;
/// 4 the Caps light, 8 the Num light on (what the keyboards are told).
#[unsafe(no_mangle)]
pub extern "C" fn axrwl_locks() -> i64 {
    with(0, |_, core| {
        let Some(kb) = core.seat.get_keyboard() else { return 0 };
        let m = kb.modifier_state();
        let l = kb.led_state();
        i64::from(m.caps_lock)
            | i64::from(m.num_lock) << 1
            | i64::from(l.caps == Some(true)) << 2
            | i64::from(l.num == Some(true)) << 3
    })
}

/// Where the pointer is, as `x * 100000 + y` (for the tests).
#[unsafe(no_mangle)]
pub extern "C" fn axrwl_pointer_at() -> i64 {
    with(0, |_, core| {
        let p = core.seat.get_pointer().map(|p| p.current_location()).unwrap_or_default();
        (p.x.round() as i64) * 100_000 + p.y.round() as i64
    })
}

/// Whether the session is locked (1), for the tests.
#[unsafe(no_mangle)]
pub extern "C" fn axrwl_locked() -> i64 {
    with(0, |_, core| i64::from(core.locked))
}

/// A `call` key: the config's Lua function `name` (rwl's key-triggered macros).
///
/// # Safety
/// `name` must be a NUL-terminated string (an Axion `String` is).
#[unsafe(no_mangle)]
pub unsafe extern "C" fn axrwl_call(name: *const c_char) -> i64 {
    if name.is_null() {
        return 0;
    }
    // SAFETY: the caller passes a NUL-terminated string
    let name = unsafe { CStr::from_ptr(name) }.to_string_lossy().into_owned();
    with(0, |_, core| {
        hooks::call(core, &name);
        1
    })
}

/// `on_window_rule`'s override for window `id`, the window manager placing it: 0 tags (0 none),
/// 1 floating, 2 switch_to_tag (-1 none, 0 no, 1 yes), 3 the monitor's index (-1 none), 4 the
/// scratch key's character (0 none).
#[unsafe(no_mangle)]
pub extern "C" fn axrwl_rule_override(id: i64, field: i64) -> i64 {
    with(-1, |_, core| {
        let Some(r) = core.hooks.rules.get(&id) else { return if field == 0 || field == 4 { 0 } else { -1 } };
        match field {
            0 => r.tags.unwrap_or(0),
            1 => r.floating.map_or(-1, i64::from),
            2 => r.switch_to_tag.map_or(-1, i64::from),
            3 => r.monitor.unwrap_or(-1),
            4 => r.scratch_key.map_or(0, |c| i64::from(u32::from(c))),
            _ => -1,
        }
    })
}

/// `on_window_rule`'s overrides for window `id` (as `axrwl_rule_override`, every field at once).
#[repr(C)]
pub struct RuleOverride {
    tags: i64,
    floating: i64,
    switch_to_tag: i64,
    monitor: i64,
    scratch: i64,
}

/// # Safety
/// `out` must point to a writable `RuleOverride`.
#[unsafe(no_mangle)]
pub unsafe extern "C" fn axrwl_rule_overrides(out: *mut RuleOverride, id: i64) -> i64 {
    let o = RuleOverride {
        tags: axrwl_rule_override(id, 0),
        floating: axrwl_rule_override(id, 1),
        switch_to_tag: axrwl_rule_override(id, 2),
        monitor: axrwl_rule_override(id, 3),
        scratch: axrwl_rule_override(id, 4),
    };
    if !out.is_null() {
        // SAFETY: the caller passes a writable `RuleOverride`
        unsafe { out.write(o) };
    }
    0
}

/// The "lua" layout (rwl's `on_arrange`): the cells of `n` tiled windows in the area at `x`,
/// `y`, `w` x `h` of a monitor with master width `mfact` percent and `nmaster`, its layout's
/// `symbol`, border `bw`; read back with `axrwl_arranged`. The number of cells.
///
/// # Safety
/// `symbol` must be a NUL-terminated string (an Axion `String` is).
#[unsafe(no_mangle)]
#[allow(clippy::too_many_arguments)]
pub unsafe extern "C" fn axrwl_lua_arrange(n: i64, x: i64, y: i64, w: i64, h: i64, mfact: i64, nmaster: i64, symbol: *const c_char, bw: i64) -> i64 {
    let symbol = if symbol.is_null() {
        String::new()
    } else {
        // SAFETY: the caller passes a NUL-terminated string
        unsafe { CStr::from_ptr(symbol) }.to_string_lossy().into_owned()
    };
    let cells = hooks::arrange(n, (x, y, w, h), mfact as f64 / 100.0, nmaster, &symbol, bw);
    let len = cells.len() as i64;
    ARRANGED.with(|a| *a.borrow_mut() = cells);
    len
}

thread_local! {
    static ARRANGED: RefCell<Vec<(i64, i64, i64, i64)>> = const { RefCell::new(Vec::new()) };
}

/// Cell `i` of the last `axrwl_lua_arrange`: field 0 x, 1 y, 2 width, 3 height.
#[unsafe(no_mangle)]
pub extern "C" fn axrwl_arranged(i: i64, field: i64) -> i64 {
    ARRANGED.with(|a| {
        a.borrow().get(i as usize).map_or(0, |c| match field {
            0 => c.0,
            1 => c.1,
            2 => c.2,
            _ => c.3,
        })
    })
}

/// Gives window `id` the keyboard focus and raises it (0: no window has it).
#[unsafe(no_mangle)]
pub extern "C" fn axrwl_focus(id: i64) -> i64 {
    with(0, |_, core| {
        let serial = SERIAL_COUNTER.next_serial();
        let target = core.windows.get(&id).cloned();
        for w in core.space.elements() {
            let on = target.as_ref() == Some(w);
            if w.set_activated(on) {
                if let Some(t) = w.toplevel() {
                    if t.is_initial_configure_sent() {
                        t.send_pending_configure();
                    }
                }
            }
            if let Some(x) = w.x11_surface() {
                let _ = x.set_activated(on);
            }
        }
        if let Some(w) = &target {
            core.space.raise_element(w, true);
            if let (Some(x), Some(xwm)) = (w.x11_surface(), core.xwm.as_mut()) {
                let _ = xwm.raise_window(x);
            }
        }
        core.restack();
        core.wm_focus_id = if target.is_some() { id } else { 0 };
        let surface = target.as_ref().and_then(surface_of);
        core.wm_focus = surface.clone();
        // (while the bar's prompt holds the keyboard, the window gets it back afterwards; while
        // locked, as the lock goes)
        if core.locked || core.layer_focus.as_ref().is_some_and(Resource::is_alive) {
            return 1;
        }
        core.layer_focus = None;
        if let Some(k) = core.seat.get_keyboard() {
            k.set_focus(core, surface, serial);
        }
        if let Some(w) = &target {
            x11_input_focus(core, w, serial);
        }
        1
    })
}

/// An X11 window focused: the X server's input focus put on it too (and WM_TAKE_FOCUS sent, as
/// its input model asks). The keyboard's focus is a Wayland surface, which XWayland is told
/// about, but the X server sends the keys to its own input focus — left where it was, an X11
/// program's keys went to the X11 window focused before (two image viewers: `q` in one closed
/// the other). Smithay does both through the X11 window's keyboard target, whose Wayland half
/// repeats the enter the keyboard just sent (harmless to XWayland).
fn x11_input_focus(core: &mut Core, w: &Window, serial: smithay::utils::Serial) {
    use smithay::input::keyboard::KeyboardTarget as _;
    let Some(x) = w.x11_surface().cloned() else { return };
    let seat = core.seat.clone();
    x.enter(&seat, core, Vec::new(), serial);
}

/// The window holding the keyboard (0: none; -1 a layer surface, the bar's prompt), for the
/// window manager's test reports.
#[unsafe(no_mangle)]
pub extern "C" fn axrwl_keyboard_focus(_: i64) -> i64 {
    with(0, |_, core| {
        let Some(s) = core.seat.get_keyboard().and_then(|k| k.current_focus()) else { return 0 };
        if core.layer_focus.as_ref() == Some(&s) {
            return -1;
        }
        core.windows
            .iter()
            .find(|(_, w)| surface_of(w).as_ref() == Some(&s))
            .map_or(0, |(id, _)| *id)
    })
}

/// The test scripts' `ptr=X*100000+Y`: the pointer moved to (`x`, `y`) as a mouse moves it (a
/// motion the window under it, or a grab — a drag and drop — gets; not a warp).
#[unsafe(no_mangle)]
pub extern "C" fn axrwl_test_pointer(x: i64, y: i64) -> i64 {
    with(0, |_, core| {
        let pos: Point<f64, Logical> = (x as f64, y as f64).into();
        core.cursor_activity();
        core.pointer_to(pos, input_time());
        1
    })
}

/// The test scripts' `btn=1` / `btn=0`: the left button pressed / let go where the pointer is,
/// as a mouse sends it to the pointer's focus or grab (no binding is looked up).
#[unsafe(no_mangle)]
pub extern "C" fn axrwl_test_button(pressed: i64) -> i64 {
    with(0, |_, core| {
        let Some(pointer) = core.seat.get_pointer() else { return 0 };
        let state = if pressed != 0 { ButtonState::Pressed } else { ButtonState::Released };
        let serial = SERIAL_COUNTER.next_serial();
        pointer.button(core, &ButtonEvent { button: 0x110, state, serial, time: input_time() });
        pointer.frame(core);
        1
    })
}

/// The test scripts' `tap=MODS`: the keys of rwl's mod-tap gesture as a keyboard sends them —
/// Mod pressed, the other modifiers of `mods` tapped while it is held, Mod let go.
#[unsafe(no_mangle)]
pub extern "C" fn axrwl_test_tap(mods: i64) -> i64 {
    with(0, |_, core| {
        let modkey = if std::env::var("AXRWL_MOD").is_ok_and(|v| v == "alt") { 8 } else { 64 };
        let extra = (mods as u32) & !modkey;
        let app = core.focused_app();
        core.mod_bits = 0;
        core.mod_tap_key(true, modkey, &app);
        if extra != 0 {
            core.mod_tap_key(true, modkey | extra, &app);
            core.mod_tap_key(false, modkey, &app);
        }
        core.mod_tap_key(false, 0, &app);
        1
    })
}

/// Asks window `id` to close.
#[unsafe(no_mangle)]
pub extern "C" fn axrwl_close(id: i64) -> i64 {
    with(0, |_, core| i64::from(close_window(core, id)))
}

/// Window `id` asked to close (it fades out meanwhile; it may refuse: a "save changes?").
pub(crate) fn close_window(core: &mut Core, id: i64) -> bool {
    let Some(w) = core.windows.get(&id) else { return false };
    core.fx.closing(&core.input_cfg.effects, id);
    if let Some(t) = w.toplevel() {
        t.send_close();
    } else if let Some(x) = w.x11_surface() {
        let _ = x.close();
    }
    true
}

/// Runs `cmd` with `sh -c`, connected to this compositor.
///
/// # Safety
/// `cmd` must be a NUL-terminated string (an Axion `String` is).
#[unsafe(no_mangle)]
pub unsafe extern "C" fn axrwl_spawn(cmd: *const c_char) -> i64 {
    if cmd.is_null() {
        return 0;
    }
    // SAFETY: the caller passes a NUL-terminated string
    let cmd = unsafe { CStr::from_ptr(cmd) }.to_string_lossy().into_owned();
    with(0, |_, core| spawn(core, &cmd))
}

/// Runs `cmd` with `sh -c` (rwl's configure_child: XWayland's display once it runs; the
/// config's cursor). 1 when it started.
pub(crate) fn spawn(core: &Core, cmd: &str) -> i64 {
    let mut c = std::process::Command::new("sh");
    c.arg("-c").arg(cmd);
    if let Some(n) = core.xdisplay {
        c.env("DISPLAY", format!(":{n}"));
    }
    if !core.input_cfg.cursor_theme.is_empty() {
        c.env("XCURSOR_THEME", &core.input_cfg.cursor_theme);
    }
    if core.input_cfg.cursor_size > 0 {
        c.env("XCURSOR_SIZE", core.input_cfg.cursor_size.to_string());
    }
    i64::from(actions::spawn_reparented(&mut c).is_ok())
}

/// Component `i` of window `id`'s geometry as mapped: 0 x, 1 y, 2 width, 3 height (the size the
/// window manager asked for); -1 for an unknown window.
#[unsafe(no_mangle)]
pub extern "C" fn axrwl_geometry(id: i64, i: i64) -> i64 {
    with(-1, |_, core| {
        let Some(w) = core.windows.get(&id) else {
            return -1;
        };
        let loc = core.space.element_location(w).unwrap_or_default();
        let size = w
            .toplevel()
            .and_then(|t| t.with_pending_state(|s| s.size))
            .unwrap_or_else(|| w.geometry().size);
        match i {
            0 => i64::from(loc.x),
            1 => i64::from(loc.y),
            2 => i64::from(size.w),
            3 => i64::from(size.h),
            _ => -1,
        }
    })
}

/// A rectangle: an Axion `foreign struct Box`.
#[repr(C)]
pub struct BoxC {
    x: i64,
    y: i64,
    w: i64,
    h: i64,
}

/// Window `id`'s geometry as `axrwl_geometry` gives it, every component at once (all -1 for an
/// unknown window).
///
/// # Safety
/// `out` must point to a writable `BoxC`.
#[unsafe(no_mangle)]
pub unsafe extern "C" fn axrwl_window_box(out: *mut BoxC, id: i64) -> i64 {
    let b = BoxC { x: axrwl_geometry(id, 0), y: axrwl_geometry(id, 1), w: axrwl_geometry(id, 2), h: axrwl_geometry(id, 3) };
    if !out.is_null() {
        // SAFETY: the caller passes a writable `BoxC`
        unsafe { out.write(b) };
    }
    0
}

/// Cell `i` of the last "lua" layout (as `axrwl_arranged`, every component at once).
///
/// # Safety
/// `out` must point to a writable `BoxC`.
#[unsafe(no_mangle)]
pub unsafe extern "C" fn axrwl_arranged_box(out: *mut BoxC, i: i64) -> i64 {
    let b = BoxC { x: axrwl_arranged(i, 0), y: axrwl_arranged(i, 1), w: axrwl_arranged(i, 2), h: axrwl_arranged(i, 3) };
    if !out.is_null() {
        // SAFETY: the caller passes a writable `BoxC`
        unsafe { out.write(b) };
    }
    0
}

/// The id of the window with the keyboard focus (0: none).
#[unsafe(no_mangle)]
pub extern "C" fn axrwl_focused() -> i64 {
    with(0, |_, core| {
        let f = core.seat.get_keyboard().and_then(|k| k.current_focus());
        f.and_then(|s| core.id_of(&s)).unwrap_or(0)
    })
}

/// Stops the compositor: the event loop ends and the state is dropped (clients disconnect).
#[unsafe(no_mangle)]
pub extern "C" fn axrwl_quit() -> i64 {
    CORE.with(|c| {
        if let Some((_, core)) = c.borrow_mut().as_mut() {
            core.signal.stop();
            ipc::unregister(core);
        }
        *c.borrow_mut() = None;
    });
    0
}

/// The binding of a combination for the app `app`: one whose pattern `app` contains, else one
/// without a pattern (as rwl).
fn pick_binding(list: &[(String, i64)], app: &str) -> Option<i64> {
    list.iter()
        .find(|(p, _)| !p.is_empty() && app.contains(p.as_str()))
        .or_else(|| list.iter().find(|(p, _)| p.is_empty()))
        .map(|(_, b)| *b)
}

/// A plain 12 x 19 arrow (black, white outline), when no cursor theme is found.
fn builtin_arrow() -> (MemoryRenderBuffer, Point<i32, Logical>) {
    const ROWS: [&str; 19] = [
        "B...........", "BB..........", "BWB.........", "BWWB........", "BWWWB.......", "BWWWWB......",
        "BWWWWWB.....", "BWWWWWWB....", "BWWWWWWWB...", "BWWWWWWWWB..", "BWWWWWWWWWB.", "BWWWWWWBBBBB",
        "BWWWBWWB....", "BWWBBWWB....", "BWB..BWWB...", "BB...BWWB...", "B.....BWWB..", "......BWWB..",
        ".......BB...",
    ];
    let mut px = Vec::with_capacity(12 * 19 * 4);
    for row in ROWS {
        for c in row.bytes() {
            px.extend_from_slice(match c {
                b'B' => &[0, 0, 0, 255],
                b'W' => &[255, 255, 255, 255],
                _ => &[0, 0, 0, 0],
            });
        }
    }
    (MemoryRenderBuffer::from_slice(&px, Fourcc::Abgr8888, (12, 19), 1, Transform::Normal, None), (0, 0).into())
}

/// The arrow of cursor theme `theme` at the size nearest `size`, as a buffer and its hotspot.
fn load_cursor(theme: &str, size: u32, name: &str) -> Option<(MemoryRenderBuffer, Point<i32, Logical>)> {
    let t = xcursor::CursorTheme::load(theme);
    let path = t
        .load_icon(name)
        .or_else(|| (name == "default").then(|| t.load_icon("left_ptr")).flatten())?;
    let data = std::fs::read(path).ok()?;
    let images = xcursor::parser::parse_xcursor(&data)?;
    let img = images
        .iter()
        .min_by_key(|i| (i64::from(i.size) - i64::from(size)).abs())?;
    let buf = MemoryRenderBuffer::from_slice(
        &img.pixels_rgba,
        Fourcc::Abgr8888,
        (img.width as i32, img.height as i32),
        1,
        Transform::Normal,
        None,
    );
    Some((buf, (img.xhot as i32, img.yhot as i32).into()))
}

/// Reading rwl's `config.lua`: the Lua runs as in rwl, and the tables the window manager uses are
/// written out as lines for it (`axrwl_load_config`). Interpreting them is the window manager's.
mod config {
    use mlua::{Lua, Table, Value};
    use smithay::input::keyboard::xkb;
    use std::fmt::Write as _;

    /// A number field (an integer, a float truncated, a boolean as 0/1).
    fn num(t: &Table, k: &str) -> Option<f64> {
        match t.get::<Value>(k).ok()? {
            Value::Integer(i) => Some(i as f64),
            Value::Number(f) => Some(f),
            Value::Boolean(b) => Some(f64::from(u8::from(b))),
            _ => None,
        }
    }

    fn int(t: &Table, k: &str) -> Option<i64> {
        match t.get::<Value>(k).ok()? {
            Value::Integer(i) => Some(i),
            Value::Number(f) => Some(f.round() as i64),
            Value::Boolean(b) => Some(i64::from(b)),
            _ => None,
        }
    }

    fn string(t: &Table, k: &str) -> Option<String> {
        match t.get::<Value>(k).ok()? {
            Value::String(s) => Some(s.to_string_lossy()),
            _ => None,
        }
    }

    /// A command — a string, or an argv table — as one shell command line.
    fn command(v: Value) -> Option<String> {
        match v {
            Value::String(s) => Some(s.to_string_lossy()),
            Value::Table(t) => {
                let words: Vec<String> = t
                    .sequence_values::<String>()
                    .filter_map(Result::ok)
                    .map(|w| quote(&w))
                    .collect();
                (!words.is_empty()).then(|| words.join(" "))
            }
            _ => None,
        }
    }

    pub(crate) fn quote(w: &str) -> String {
        let plain = !w.is_empty()
            && w.bytes().all(|b| b.is_ascii_alphanumeric() || b"_@%+=:,./-".contains(&b));
        if plain { w.to_string() } else { format!("'{}'", w.replace('\'', "'\\''")) }
    }

    /// rwl's modifier letters: M Super (64), C Ctrl (4), S Shift (1), A Alt (8).
    fn mods(s: &str) -> i64 {
        s.chars()
            .map(|c| match c {
                'M' => 64,
                'C' => 4,
                'S' => 1,
                'A' => 8,
                _ => 0,
            })
            .fold(0, |a, b| a | b)
    }

    /// A key name: one printable ASCII character is its own keysym, else an XKB name.
    pub fn keysym(name: &str) -> Option<u32> {
        if let [b] = name.as_bytes() {
            if (b' '..=b'~').contains(b) {
                return Some(u32::from(*b));
            }
        }
        let k = xkb::keysym_from_name(name, xkb::KEYSYM_NO_FLAGS).raw();
        (k != 0).then_some(k)
    }

    /// The one number an action takes: a direction, a step (a float delta in hundredths: mfact
    /// in percent), a layout index (rwl's usize::MAX "toggle" → -1), a tag mask, a VT.
    fn arg(t: &Table) -> i64 {
        if let Some(d) = int(t, "dir") {
            return d;
        }
        if let Some(d) = num(t, "delta") {
            return if d.fract() != 0.0 { (d * 100.0).round() as i64 } else { d as i64 };
        }
        if let Some(i) = int(t, "index") {
            return if i > 1_000_000 { -1 } else { i };
        }
        int(t, "mask").or_else(|| int(t, "vt")).unwrap_or(0)
    }

    fn button_code(v: Value) -> Option<i64> {
        match v {
            Value::String(s) => match s.to_string_lossy().as_str() {
                "left" => Some(0x110),
                "right" => Some(0x111),
                "middle" => Some(0x112),
                other => other.parse().ok(),
            },
            Value::Integer(i) => Some(i),
            _ => None,
        }
    }

    /// The config's input sections, the core's own (rwl's `keyboard`, `touchpad`, `mouse`,
    /// `cursor`): applied by it, not written out.
    #[derive(Clone, Debug)]
    pub struct Input {
        /// rwl's xkb_rules ("" the default rules), and NumLock / CapsLock locked at start
        pub xkb_rules: String,
        pub numlock: bool,
        pub capslock: bool,
        pub xkb_layout: String,
        pub xkb_variant: String,
        pub xkb_options: String,
        pub xkb_model: String,
        pub repeat_rate: i32,
        pub repeat_delay: i32,
        pub touchpad: Pointer,
        pub mouse: Pointer,
        pub cursor_theme: String,
        pub cursor_size: u32,
        /// seconds without pointer activity before the pointer hides (rwl's; 0: never)
        pub cursor_timeout: u64,
        pub pip: Pip,
        pub overview: Overview,
        pub wallpaper: crate::wallpaper::Settings,
        /// rwl's `windows.corner_radius` (0: square corners)
        pub corner_radius: u32,
        /// rwl's `windows.fullscreen_bg`: the colour under everything (straight RGBA)
        pub fullscreen_bg: [f32; 4],
        /// rwl's `effects` table
        pub effects: crate::effects::Settings,
        /// rwl's `monitor_rules` (a list, or one rule as a flat table)
        pub monitor_rules: Vec<MonitorRule>,
        /// the config's `layouts`: (symbol, kind)
        pub layouts: Vec<(String, String)>,
        /// rwl's `startup_cmds`, as shell command lines
        pub startup_cmds: Vec<String>,
    }

    /// rwl's VRR setting of a screen: off, on, on while a window is fullscreen there.
    #[derive(Clone, Copy, Debug, PartialEq, Eq, Default)]
    pub enum Vrr {
        #[default]
        Off,
        On,
        OnDemand,
    }

    /// One of rwl's `monitor_rules`: the screens whose names start with `name` (none: every
    /// other screen) — their master width and count and first layout (the window manager's,
    /// `axrwl_mon_rule`), and their scale, rotation, place (x, y; -1: right of the others) and
    /// VRR (the core's).
    #[derive(Clone, Debug)]
    pub struct MonitorRule {
        pub name: Option<String>,
        pub mfact: f64,
        pub nmaster: i64,
        pub scale: f64,
        pub layout: i64,
        pub transform: smithay::utils::Transform,
        pub x: i32,
        pub y: i32,
        pub vrr: Vrr,
    }

    impl Default for MonitorRule {
        fn default() -> Self {
            MonitorRule {
                name: None,
                mfact: 0.55,
                nmaster: 1,
                scale: 1.0,
                layout: 0,
                transform: smithay::utils::Transform::Normal,
                x: -1,
                y: -1,
                vrr: Vrr::Off,
            }
        }
    }

    /// rwl's matching: the first rule whose name `name` starts with, else the last one without
    /// a name, else the first one (none: no rules).
    pub fn rule_for<'a>(rules: &'a [MonitorRule], name: &str) -> Option<&'a MonitorRule> {
        rules
            .iter()
            .find(|r| r.name.as_deref().is_some_and(|p| name.starts_with(p)))
            .or_else(|| rules.iter().rev().find(|r| r.name.is_none()))
            .or_else(|| rules.first())
    }

    fn monitor_rule(t: &Table) -> MonitorRule {
        let d = MonitorRule::default();
        use smithay::utils::Transform as T;
        let transform = match string(t, "transform").as_deref() {
            Some("90") => T::_90,
            Some("180") => T::_180,
            Some("270") => T::_270,
            Some("flipped") => T::Flipped,
            Some("flipped90") => T::Flipped90,
            Some("flipped180") => T::Flipped180,
            Some("flipped270") => T::Flipped270,
            _ => T::Normal,
        };
        MonitorRule {
            name: string(t, "name").filter(|n| !n.is_empty()),
            mfact: num(t, "mfact").unwrap_or(d.mfact),
            nmaster: int(t, "nmaster").unwrap_or(d.nmaster),
            scale: num(t, "scale").filter(|s| *s > 0.0).unwrap_or(d.scale),
            layout: int(t, "layout").unwrap_or(d.layout).max(0),
            transform,
            x: int(t, "x").map_or(d.x, |v| v as i32),
            y: int(t, "y").map_or(d.y, |v| v as i32),
            vrr: match string(t, "vrr").as_deref() {
                Some("on") => Vrr::On,
                Some("ondemand") => Vrr::OnDemand,
                _ => Vrr::Off,
            },
        }
    }

    /// rwl's `pip` table: the box's width (its height follows the window), its margin from the
    /// screen's edges, its border, its corner (0 top-left, 1 top-right, 2 bottom-right, 3
    /// bottom-left).
    #[derive(Clone, Debug)]
    pub struct Pip {
        pub width: u32,
        pub margin: u32,
        pub border_px: u32,
        pub border_color: [f32; 4],
        pub corner: u8,
    }

    /// rwl's `overview` table.
    #[derive(Clone, Debug)]
    pub struct Overview {
        pub hint_keys: String,
        pub dim: [f32; 4],
        pub padding: u32,
        pub highlight_color: [f32; 4],
        pub highlight_px: u32,
        pub border_color: [f32; 4],
        pub border_px: u32,
        /// rwl's open/close zoom, in ms (0: none)
        pub anim_ms: u32,
    }

    /// 0xRRGGBBAA as premultiplied RGBA.
    pub fn rgba(c: i64) -> [f32; 4] {
        let f = |shift: u32| ((c >> shift) & 0xff) as f32 / 255.0;
        let a = f(0);
        [f(24) * a, f(16) * a, f(8) * a, a]
    }

    impl Default for Pip {
        fn default() -> Self {
            Pip { width: 480, margin: 24, border_px: 2, border_color: rgba(0xffff_ffff), corner: 2 }
        }
    }

    impl Default for Overview {
        fn default() -> Self {
            Overview {
                hint_keys: "asdfghjkl".into(),
                dim: rgba(0x0000_0099),
                padding: 40,
                highlight_color: rgba(0xdf73_ffff),
                highlight_px: 2,
                border_color: rgba(0x8888_88aa),
                border_px: 1,
                anim_ms: 180,
            }
        }
    }

    #[derive(Clone, Debug)]
    pub struct Pointer {
        pub tap_to_click: bool,
        pub tap_and_drag: bool,
        pub natural_scrolling: bool,
        pub disable_while_typing: bool,
        pub left_handed: bool,
        pub middle_button_emulation: bool,
        pub accel_flat: bool,
        pub accel_speed: f64,
        /// rwl's: a tap-drag goes on briefly after the finger lifts
        pub drag_lock: bool,
        /// "no_scroll" | "two_finger" | "edge" | "on_button_down" ("" the device's own)
        pub scroll_method: String,
        /// "button_areas" | "clickfinger" ("" the device's own)
        pub click_method: String,
        /// a two-finger tap is the middle button (`left_middle_right`), else the right one
        pub tap_lmr: bool,
        /// scroll deltas scaled by this (libinput has no wheel speed)
        pub scroll_factor: f64,
    }

    impl Default for Pointer {
        /// rwl's mouse defaults (the touchpad's add tapping and disable-while-typing)
        fn default() -> Self {
            Pointer {
                tap_to_click: false,
                tap_and_drag: false,
                natural_scrolling: false,
                disable_while_typing: false,
                left_handed: false,
                middle_button_emulation: false,
                accel_flat: false,
                accel_speed: 0.0,
                drag_lock: true,
                scroll_method: String::new(),
                click_method: String::new(),
                tap_lmr: false,
                scroll_factor: 1.0,
            }
        }
    }

    impl Default for Input {
        fn default() -> Self {
            Input {
                xkb_layout: String::new(),
                xkb_variant: String::new(),
                xkb_options: String::new(),
                xkb_model: String::new(),
                repeat_rate: 25,
                repeat_delay: 600,
                touchpad: Pointer {
                    tap_to_click: true,
                    disable_while_typing: true,
                    ..Pointer::default()
                },
                mouse: Pointer::default(),
                xkb_rules: String::new(),
                numlock: true,
                capslock: false,
                cursor_theme: String::new(),
                cursor_size: 0,
                cursor_timeout: 5,
                pip: Pip::default(),
                overview: Overview::default(),
                wallpaper: crate::wallpaper::Settings::default(),
                corner_radius: 0,
                fullscreen_bg: [0.0, 0.0, 0.0, 1.0],
                effects: crate::effects::Settings::default(),
                monitor_rules: Vec::new(),
                layouts: Vec::new(),
                startup_cmds: Vec::new(),
            }
        }
    }

    /// rwl's colours: 0xRRGGBBAA, or {r, g, b, a} in 0–1 (straight)
    fn color(t: &Table, k: &str, d: [f32; 4]) -> [f32; 4] {
        match t.get::<Value>(k) {
            Ok(Value::Integer(n)) => {
                let f = |shift: u32| ((n >> shift) & 0xff) as f32 / 255.0;
                [f(24), f(16), f(8), f(0)]
            }
            Ok(Value::Table(a)) => [
                a.get::<f32>(1).unwrap_or(d[0]),
                a.get::<f32>(2).unwrap_or(d[1]),
                a.get::<f32>(3).unwrap_or(d[2]),
                a.get::<f32>(4).unwrap_or(d[3]),
            ],
            _ => d,
        }
    }

    fn flag(t: &Table, k: &str, d: bool) -> bool {
        match t.get::<Value>(k) {
            Ok(Value::Boolean(b)) => b,
            _ => d,
        }
    }

    fn pointer(t: &Table, d: &Pointer) -> Pointer {
        Pointer {
            tap_to_click: flag(t, "tap_to_click", d.tap_to_click),
            tap_and_drag: flag(t, "tap_and_drag", d.tap_and_drag),
            natural_scrolling: flag(t, "natural_scrolling", d.natural_scrolling),
            disable_while_typing: flag(t, "disable_while_typing", d.disable_while_typing),
            left_handed: flag(t, "left_handed", d.left_handed),
            middle_button_emulation: flag(t, "middle_button_emulation", d.middle_button_emulation),
            accel_flat: string(t, "accel_profile").map_or(d.accel_flat, |p| p == "flat"),
            accel_speed: num(t, "accel_speed").unwrap_or(d.accel_speed),
            drag_lock: flag(t, "drag_lock", d.drag_lock),
            scroll_method: string(t, "scroll_method").unwrap_or_else(|| d.scroll_method.clone()),
            click_method: string(t, "click_method").unwrap_or_else(|| d.click_method.clone()),
            tap_lmr: string(t, "tap_button_map").map_or(d.tap_lmr, |m| m == "left_middle_right"),
            scroll_factor: num(t, "scroll_factor").unwrap_or(d.scroll_factor),
        }
    }

    fn input(g: &Table) -> Input {
        let mut i = Input::default();
        if let Ok(k) = g.get::<Table>("keyboard") {
            i.xkb_layout = string(&k, "xkb_layout").unwrap_or_default();
            i.xkb_variant = string(&k, "xkb_variant").unwrap_or_default();
            i.xkb_options = string(&k, "xkb_options").unwrap_or_default();
            i.xkb_model = string(&k, "xkb_model").unwrap_or_default();
            i.repeat_rate = int(&k, "repeat_rate").map_or(i.repeat_rate, |v| v as i32);
            i.repeat_delay = int(&k, "repeat_delay").map_or(i.repeat_delay, |v| v as i32);
            i.xkb_rules = string(&k, "xkb_rules").unwrap_or_default();
            i.numlock = flag(&k, "numlock", i.numlock);
            i.capslock = flag(&k, "capslock", i.capslock);
        }
        if let Ok(t) = g.get::<Table>("touchpad") {
            i.touchpad = pointer(&t, &i.touchpad);
        }
        if let Ok(m) = g.get::<Table>("mouse") {
            i.mouse = pointer(&m, &i.mouse);
        }
        if let Ok(c) = g.get::<Table>("cursor") {
            i.cursor_theme = string(&c, "cursor_theme").unwrap_or_default();
            i.cursor_size = int(&c, "cursor_size").map_or(0, |v| v.max(0) as u32);
            i.cursor_timeout = int(&c, "cursor_timeout").map_or(i.cursor_timeout, |v| v.max(0) as u64);
        }
        if let Ok(p) = g.get::<Table>("pip") {
            let d = Pip::default();
            i.pip = Pip {
                width: u32_of(&p, "width", d.width),
                margin: u32_of(&p, "margin", d.margin),
                border_px: u32_of(&p, "border_px", d.border_px),
                border_color: int(&p, "border_color").map_or(d.border_color, rgba),
                corner: match string(&p, "corner").as_deref() {
                    Some("top-left" | "top_left") => 0,
                    Some("top-right" | "top_right") => 1,
                    Some("bottom-left" | "bottom_left") => 3,
                    _ => 2,
                },
            };
        }
        if let Ok(w) = g.get::<Table>("windows") {
            i.corner_radius = u32_of(&w, "corner_radius", 0);
            i.fullscreen_bg = color(&w, "fullscreen_bg", i.fullscreen_bg);
        }
        // rwl's startup_cmds: each a command line or an argv table
        if let Ok(t) = g.get::<Table>("startup_cmds") {
            i.startup_cmds = t.sequence_values::<Value>().filter_map(Result::ok).filter_map(command).collect();
        }
        // rwl's two shapes: a list of rules, or one rule as a flat table
        if let Ok(m) = g.get::<Table>("monitor_rules") {
            let list: Vec<MonitorRule> = m.sequence_values::<Table>().filter_map(Result::ok).map(|t| monitor_rule(&t)).collect();
            i.monitor_rules = if list.is_empty() { vec![monitor_rule(&m)] } else { list };
        }
        if let Ok(ls) = g.get::<Table>("layouts") {
            i.layouts = ls
                .sequence_values::<Table>()
                .filter_map(Result::ok)
                .map(|l| (string(&l, "symbol").unwrap_or_default(), string(&l, "kind").unwrap_or_default()))
                .collect();
        }
        // rwl's effects; `enable = false` turns every one off whatever the others say
        if let Ok(e) = g.get::<Table>("effects") {
            let d = crate::effects::Settings::default();
            let on = flag(&e, "enable", true);
            i.effects = crate::effects::Settings {
                fade_in_ms: if on { u32_of(&e, "fade_in_ms", d.fade_in_ms) } else { 0 },
                fade_out_ms: if on { u32_of(&e, "fade_out_ms", d.fade_out_ms) } else { 0 },
                tag_transition: on && flag(&e, "tag_transition", d.tag_transition),
                tag_transition_ms: u32_of(&e, "tag_transition_ms", d.tag_transition_ms),
                startup_zoom_ms: if on { u32_of(&e, "startup_zoom_ms", d.startup_zoom_ms) } else { 0 },
                startup_zoom_amount: num(&e, "startup_zoom_amount").unwrap_or(d.startup_zoom_amount),
                zoom_out: string(&e, "startup_zoom_direction").map_or(d.zoom_out, |s| s == "out"),
            };
        }
        if let Ok(w) = g.get::<Table>("wallpaper") {
            let mut tags: Vec<Option<String>> = Vec::new();
            if let Ok(t) = w.get::<Table>("tags") {
                for (k, v) in t.pairs::<i64, String>().filter_map(Result::ok) {
                    if (1..=62).contains(&k) {
                        let i = (k - 1) as usize;
                        if tags.len() <= i {
                            tags.resize(i + 1, None);
                        }
                        tags[i] = Some(v);
                    }
                }
            }
            i.wallpaper = crate::wallpaper::Settings {
                tags,
                default: string(&w, "default"),
                mode: crate::wallpaper::Mode::parse(&string(&w, "mode").unwrap_or_default()),
            };
        }
        if let Ok(o) = g.get::<Table>("overview") {
            let d = Overview::default();
            i.overview = Overview {
                hint_keys: string(&o, "hint_keys").unwrap_or(d.hint_keys),
                dim: int(&o, "dim").map_or(d.dim, rgba),
                padding: u32_of(&o, "padding", d.padding),
                highlight_color: int(&o, "highlight_color").map_or(d.highlight_color, rgba),
                highlight_px: u32_of(&o, "highlight_px", d.highlight_px),
                border_color: int(&o, "border_color").map_or(d.border_color, rgba),
                border_px: u32_of(&o, "border_px", d.border_px),
                anim_ms: u32_of(&o, "anim_ms", d.anim_ms),
            };
        }
        i
    }

    /// What rwl's bar reads of the config (`crate::config::get()` in it): the cursor, the
    /// corner radius, its settings (`None`: the config has no `bar` table — no bar).
    #[derive(Default)]
    pub struct Shared {
        pub cursor_theme: Option<String>,
        pub cursor_size: u32,
        pub corner_radius: u32,
        pub bar: Option<crate::bar::BarSettings>,
    }

    static SHARED: std::sync::OnceLock<std::sync::Mutex<Shared>> = std::sync::OnceLock::new();

    /// The settings the bar reads (set by each config load).
    pub fn get() -> std::sync::MutexGuard<'static, Shared> {
        let m = SHARED.get_or_init(|| std::sync::Mutex::new(Shared::default()));
        m.lock().unwrap_or_else(std::sync::PoisonError::into_inner)
    }

    fn u32_of(t: &Table, k: &str, d: u32) -> u32 {
        int(t, k).map_or(d, |v| v.clamp(0, i64::from(u32::MAX)) as u32)
    }

    /// rwl's `lua_bar_settings`: the `bar` table (and `tags.names`), over the bar's defaults.
    fn bar_settings(g: &Table) -> Option<crate::bar::BarSettings> {
        use crate::bar::{BarSettings, BlockSettings};
        let tbl = g.get::<Table>("bar").ok()?;
        let d = BarSettings::default();
        let blocks: Vec<BlockSettings> = tbl
            .get::<Table>("blocks")
            .ok()
            .map(|arr| {
                arr.sequence_values::<Table>()
                    .filter_map(Result::ok)
                    .map(|b| BlockSettings {
                        icon: string(&b, "icon").unwrap_or_default(),
                        command: string(&b, "command").unwrap_or_default(),
                        interval: u32_of(&b, "interval", 0),
                        signal: u8::try_from(u32_of(&b, "signal", 0)).unwrap_or(0),
                        command_click: string(&b, "command_click").unwrap_or_default(),
                        hover_command: string(&b, "hover_command").unwrap_or_default(),
                    })
                    .collect()
            })
            .filter(|v: &Vec<BlockSettings>| !v.is_empty())
            .unwrap_or(d.blocks.clone());
        let tag_names: Vec<String> = g
            .get::<Table>("tags")
            .ok()
            .and_then(|t| t.get::<Table>("names").ok())
            .map(|a| a.sequence_values::<String>().filter_map(Result::ok).collect())
            .filter(|v: &Vec<String>| !v.is_empty())
            .unwrap_or(d.tag_names.clone());
        let b = |k: &str, dv: bool| flag(&tbl, k, dv);
        let c = |k: &str, dv: u32| u32_of(&tbl, k, dv);
        Some(BarSettings {
            font: string(&tbl, "font").unwrap_or(d.font.clone()),
            vertical_padding: c("vertical_padding", d.vertical_padding),
            buffer_scale: c("buffer_scale", d.buffer_scale),
            hidden: b("hidden", d.hidden),
            bottom: b("bottom", d.bottom),
            hide_vacant: b("hide_vacant", d.hide_vacant),
            status_commands: b("status_commands", d.status_commands),
            center_title: b("center_title", d.center_title),
            active_color_title: b("active_color_title", d.active_color_title),
            active_fg: c("active_fg", d.active_fg),
            active_bg: c("active_bg", d.active_bg),
            occupied_fg: c("occupied_fg", d.occupied_fg),
            occupied_bg: c("occupied_bg", d.occupied_bg),
            inactive_fg: c("inactive_fg", d.inactive_fg),
            inactive_bg: c("inactive_bg", d.inactive_bg),
            urgent_fg: c("urgent_fg", d.urgent_fg),
            urgent_bg: c("urgent_bg", d.urgent_bg),
            middle_bg: c("middle_bg", d.middle_bg),
            middle_bg_selected: c("middle_bg_selected", d.middle_bg_selected),
            blocks,
            blocks_delim: string(&tbl, "blocks_delim").unwrap_or(d.blocks_delim.clone()),
            tag_names,
        })
    }

    /// rwl's config keys, by table (its `config/lua.rs`), and the ones axrwl does not act on yet.
    const TOPLEVEL: &[&str] = &[
        "tags", "rules", "layouts", "monitor_rules", "keys", "buttons", "auto_spawn", "startup_cmds",
        "bar_cmd", "bar", "windows", "effects", "keyboard", "touchpad", "mouse", "cursor",
        "pertag_layouts", "wallpaper", "overview", "pip", "swallow", "rwl",
    ];
    const UNSUPPORTED: &[&str] = &["bar_cmd", "swallow"];
    const SUB: &[(&str, &[&str])] = &[
        ("tags", &["names", "number"]),
        ("windows", &["follow", "border_px", "border_color", "focus_color", "fullscreen_bg", "auto_back_empty_tag", "corner_radius", "gaps_px", "smart_gaps"]),
        ("wallpaper", &["tags", "mode", "default"]),
        ("effects", &["enable", "fade_in_ms", "fade_out_ms", "tag_transition", "tag_transition_ms", "startup_zoom_ms", "startup_zoom_amount", "startup_zoom_direction"]),
        ("keyboard", &["xkb_rules", "xkb_model", "xkb_layout", "xkb_variant", "xkb_options", "numlock", "capslock", "repeat_rate", "repeat_delay"]),
        ("touchpad", POINTER_KEYS),
        ("mouse", POINTER_KEYS),
        ("cursor", &["mouse_focus", "warp_cursor", "cursor_timeout", "cursor_theme", "cursor_size"]),
        ("bar", &["font", "vertical_padding", "buffer_scale", "hidden", "bottom", "hide_vacant", "status_commands", "center_title", "active_color_title", "active_fg", "active_bg", "occupied_fg", "occupied_bg", "inactive_fg", "inactive_bg", "urgent_fg", "urgent_bg", "middle_bg", "middle_bg_selected", "blocks", "blocks_delim"]),
        ("overview", &["hint_keys", "dim", "padding", "anim_ms", "highlight_color", "highlight_px", "border_color", "border_px"]),
        ("pip", &["width", "margin", "border_px", "border_color", "corner"]),
    ];
    const POINTER_KEYS: &[&str] = &[
        "tap_to_click", "tap_and_drag", "drag_lock", "natural_scrolling", "disable_while_typing",
        "left_handed", "middle_button_emulation", "scroll_method", "click_method", "accel_profile",
        "accel_speed", "tap_button_map", "scroll_factor",
    ];
    /// Lua's own globals, which a config sees but does not set.
    const LUA_GLOBALS: &[&str] = &[
        "_G", "_VERSION", "string", "table", "math", "io", "os", "coroutine", "package", "debug",
        "utf8", "print", "warn", "error", "assert", "type", "tostring", "tonumber", "pairs", "ipairs",
        "next", "select", "unpack", "require", "load", "loadfile", "dofile", "pcall", "xpcall",
        "setmetatable", "getmetatable", "rawget", "rawset", "rawequal", "rawlen", "collectgarbage",
    ];

    /// Names on stderr, once per load, each key the config sets that axrwl ignores: one rwl does
    /// not know (a typo) or one axrwl does not support yet (rwl's own check, plus the latter).
    fn report_keys(g: &Table) {
        let mut unknown = Vec::new();
        let mut unsupported = Vec::new();
        for (k, v) in g.pairs::<String, Value>().flatten() {
            if LUA_GLOBALS.contains(&k.as_str()) || matches!(v, Value::Function(_)) {
                continue;
            }
            if UNSUPPORTED.contains(&k.as_str()) {
                unsupported.push(k);
            } else if !TOPLEVEL.contains(&k.as_str()) {
                unknown.push(k);
            }
        }
        for (name, keys) in SUB {
            let Ok(t) = g.get::<Table>(*name) else { continue };
            for (k, _) in t.pairs::<Value, Value>().flatten() {
                // (array parts — a list of tag names, of wallpapers — have no keys to check)
                let Value::String(k) = k else { continue };
                let k = k.to_string_lossy().to_string();
                if !keys.contains(&k.as_str()) {
                    unknown.push(format!("{name}.{k}"));
                }
            }
        }
        unknown.sort();
        unsupported.sort();
        for k in unknown {
            eprintln!("axrwl: config: unknown key `{k}` (ignored)");
        }
        for k in unsupported {
            eprintln!("axrwl: config: `{k}` is not supported yet (ignored)");
        }
    }

    pub fn dump(path: &str) -> Result<(String, Input, Lua), String> {
        let src = std::fs::read_to_string(path).map_err(|e| e.to_string())?;
        let lua = Lua::new();
        // (rwl's hook helpers, which the config's functions may name)
        crate::hooks::setup(&lua).map_err(|e| e.to_string())?;
        lua.load(&src).set_name(path).exec().map_err(|e| e.to_string())?;
        let g = lua.globals();
        report_keys(&g);
        let mut out = String::new();
        let table = |name: &str| g.get::<Table>(name).ok();
        let set = |out: &mut String, name: &str, v: Option<i64>| {
            if let Some(v) = v {
                let _ = writeln!(out, "set\t{name}\t{v}");
            }
        };
        if let Some(t) = table("tags") {
            set(&mut out, "tags", int(&t, "number"));
        }
        if let Some(w) = table("windows") {
            for k in ["follow", "border_px", "gaps_px", "smart_gaps", "border_color", "focus_color", "auto_back_empty_tag"] {
                set(&mut out, k, int(&w, k));
            }
        }
        // the rule of a screen no rule names: the window manager's defaults (each screen's own
        // through `axrwl_mon_rule`)
        let parsed = input(&g);
        if let Some(r) = rule_for(&parsed.monitor_rules, "\u{0}") {
            set(&mut out, "mfact", Some((r.mfact * 100.0).round() as i64));
            set(&mut out, "nmaster", Some(r.nmaster));
            set(&mut out, "layout", Some(r.layout));
        }
        if let Some(c) = table("cursor") {
            set(&mut out, "mouse_focus", int(&c, "mouse_focus"));
            set(&mut out, "warp_cursor", int(&c, "warp_cursor"));
        }
        // the overview's grid and hints are the window manager's
        if let Some(o) = table("overview") {
            set(&mut out, "overview_padding", int(&o, "padding"));
            if let Some(k) = string(&o, "hint_keys") {
                let _ = writeln!(out, "ovkeys\t{k}");
            }
        }
        if let Some(ls) = table("layouts") {
            for l in ls.sequence_values::<Table>().filter_map(Result::ok) {
                let _ = writeln!(out, "layout\t{}\t{}", string(&l, "kind").unwrap_or_default(), string(&l, "symbol").unwrap_or_default());
            }
        }
        if let Some(ks) = table("keys") {
            for k in ks.sequence_values::<Table>().filter_map(Result::ok) {
                // a `keyaction` is the action "send_keys" of those keys
                let keyaction = string(&k, "keyaction");
                let action = string(&k, "action").or_else(|| keyaction.as_ref().map(|_| "send_keys".into()));
                let (Some(action), Some(name)) = (action, string(&k, "key")) else {
                    continue;
                };
                // (`key = ""` is rwl's mod-tap, "tap Mod alone": keysym 0)
                let Some(sym) = (if name.is_empty() { Some(0) } else { keysym(&name) }) else {
                    eprintln!("axrwl: config: unknown key name '{name}'");
                    continue;
                };
                let m = mods(&string(&k, "mods").unwrap_or_default());
                // (a `call` key's function name, `fn`, goes as its command)
                let cmd = keyaction
                    .or_else(|| k.get::<Value>("cmd").ok().and_then(command))
                    .or_else(|| string(&k, "fn"))
                    .unwrap_or_default();
                let _ = writeln!(
                    out,
                    "key\t{m}\t{sym}\t{action}\t{}\t{cmd}\t{}\t{}",
                    arg(&k),
                    string(&k, "scratch_key").unwrap_or_default(),
                    string(&k, "app_id").unwrap_or_default()
                );
            }
        }
        if let Some(bs) = table("buttons") {
            for b in bs.sequence_values::<Table>().filter_map(Result::ok) {
                let keyaction = string(&b, "keyaction");
                let action = string(&b, "action").or_else(|| keyaction.as_ref().map(|_| "send_keys".into()));
                let (Some(action), Some(code)) = (
                    action,
                    b.get::<Value>("button").ok().and_then(button_code),
                ) else {
                    continue;
                };
                let m = mods(&string(&b, "mods").unwrap_or_default());
                let _ = writeln!(
                    out,
                    "button\t{m}\t{code}\t{action}\t{}\t{}\t\t{}",
                    arg(&b),
                    keyaction.or_else(|| string(&b, "fn")).unwrap_or_default(),
                    string(&b, "app_id").unwrap_or_default()
                );
            }
        }
        if let Some(rs) = table("rules") {
            for r in rs.sequence_values::<Table>().filter_map(Result::ok) {
                let (what, pat) = match (string(&r, "id"), string(&r, "title")) {
                    (Some(id), _) => ("id", id),
                    (None, Some(t)) => ("title", t),
                    (None, None) => ("id", String::new()),
                };
                let _ = writeln!(
                    out,
                    "rule\t{what}\t{pat}\t{}\t{}\t{}\t{}",
                    int(&r, "tags").unwrap_or(0),
                    int(&r, "switch_to_tag").unwrap_or(0),
                    int(&r, "floating").unwrap_or(0),
                    string(&r, "scratch_key").unwrap_or_default()
                );
            }
        }
        // rwl's per-tag layouts: a layout (a kind's name or an index), or a list by window count
        if let Some(p) = table("pertag_layouts") {
            let one = |v: &Value| match v {
                Value::String(s) => Some(s.to_string_lossy()),
                Value::Integer(i) => Some(format!("#{i}")),
                _ => None,
            };
            for (tag, v) in p.pairs::<i64, Value>().filter_map(Result::ok) {
                let names: Vec<String> = match &v {
                    Value::Table(t) => t.sequence_values::<Value>().filter_map(Result::ok).filter_map(|x| one(&x)).collect(),
                    other => one(other).into_iter().collect(),
                };
                let fixed = !matches!(v, Value::Table(_));
                let _ = writeln!(out, "pertag\t{tag}\t{}\t{}", i64::from(fixed), names.join(","));
            }
        }
        if let Some(a) = table("auto_spawn") {
            for (tag, cmd) in a.pairs::<i64, Value>().filter_map(Result::ok) {
                if let Some(c) = command(cmd) {
                    let _ = writeln!(out, "autospawn\t{tag}\t{c}");
                }
            }
        }
        // what the bar reads
        {
            let i = input(&g);
            let mut sh = get();
            sh.cursor_theme = Some(i.cursor_theme.clone()).filter(|t| !t.is_empty());
            sh.cursor_size = i.cursor_size;
            sh.corner_radius = g
                .get::<Table>("windows")
                .ok()
                .map_or(0, |w| u32_of(&w, "corner_radius", 0));
            sh.bar = bar_settings(&g);
        }
        drop(g);
        Ok((out, parsed, lua))
    }
}
