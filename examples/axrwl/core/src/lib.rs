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
use std::time::Duration;

use smithay::backend::input::{
    AbsolutePositionEvent, Axis, AxisSource, ButtonState, Event, InputBackend, InputEvent, KeyState,
    KeyboardKeyEvent, PointerAxisEvent, PointerButtonEvent,
};
use smithay::backend::renderer::damage::OutputDamageTracker;
use smithay::backend::renderer::element::Kind;
use smithay::backend::renderer::element::solid::{SolidColorBuffer, SolidColorRenderElement};
use smithay::input::pointer::AxisFrame;
use smithay::backend::renderer::gles::GlesRenderer;
use smithay::backend::renderer::utils::on_commit_buffer_handler;
use smithay::backend::winit::{self, WinitEvent};
use smithay::desktop::{PopupKind, PopupManager, Space, Window, WindowSurfaceType};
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
    events: VecDeque<(i64, [i64; 4])>,
    /// the arguments of the event `axrwl_next_event` returned last
    current: [i64; 4],
    /// key bindings the window manager takes: (mods, keysym) → binding id
    bindings: HashMap<(u32, u32), i64>,
    /// each window's border, as the window manager set it (`axrwl_set_border`)
    borders: HashMap<i64, Border>,
    /// the modifier bits of Mod (`axrwl_set_mod`): Mod + a button starts a move/resize grab
    mod_bits: u32,
    /// the window under the pointer when it last moved (0: none), to report entering another
    hovered: i64,
    /// a Mod + button grab in progress: pointer events go to the window manager, not the clients
    grabbing: bool,
    quit: bool,
}

/// A window's border: `width` pixels around it, outside its geometry, in `color` (premultiplied
/// RGBA); four solid-colour buffers, one per side, kept so unchanged sides are not redrawn.
struct Border {
    width: i32,
    color: [f32; 4],
    sides: [SolidColorBuffer; 4],
}

thread_local! {
    static CORE: RefCell<Option<(EventLoop<'static, Core>, Core)>> = const { RefCell::new(None) };
}

impl Core {
    fn id_of(&self, surface: &WlSurface) -> Option<i64> {
        self.windows
            .iter()
            .find(|(_, w)| w.toplevel().is_some_and(|t| t.wl_surface() == surface))
            .map(|(id, _)| *id)
    }

    fn push(&mut self, kind: i64, args: [i64; 4]) {
        self.events.push_back((kind, args));
    }

    /// The borders to draw: four rectangles around each mapped window that has one, outside its
    /// geometry (the window manager leaves the room, placing the window `width` pixels in).
    fn border_elements(&mut self) -> Vec<SolidColorRenderElement> {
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
            // the size asked of the window (where the border belongs), else the one it has
            let size = w
                .toplevel()
                .and_then(|t| t.with_pending_state(|s| s.size))
                .unwrap_or_else(|| w.geometry().size);
            let bw = b.width;
            let rects: [((i32, i32), (i32, i32)); 4] = [
                ((loc.x - bw, loc.y - bw), (size.w + 2 * bw, bw)),
                ((loc.x - bw, loc.y + size.h), (size.w + 2 * bw, bw)),
                ((loc.x - bw, loc.y), (bw, size.h)),
                ((loc.x + size.w, loc.y), (bw, size.h)),
            ];
            for (side, (at, sz)) in b.sides.iter_mut().zip(rects) {
                side.update(sz, b.color);
                out.push(SolidColorRenderElement::from_buffer(side, at, 1.0, 1.0, Kind::Unspecified));
            }
        }
        out
    }

    /// The modifier bits held now (Shift 1, Ctrl 4, Alt 8, Logo 64).
    fn mods_now(&self) -> u32 {
        self.seat.get_keyboard().map_or(0, |k| {
            let m = k.modifier_state();
            u32::from(m.shift) | (u32::from(m.ctrl) << 2) | (u32::from(m.alt) << 3) | (u32::from(m.logo) << 6)
        })
    }

    /// The id of the window at `pos` (0: none).
    fn window_at(&self, pos: Point<f64, Logical>) -> i64 {
        let hit = self
            .space
            .element_under(pos)
            .and_then(|(w, _)| w.toplevel().map(|t| t.wl_surface().clone()));
        hit.and_then(|s| self.id_of(&s)).unwrap_or(0)
    }

    fn surface_under(&self, pos: Point<f64, Logical>) -> Option<(WlSurface, Point<f64, Logical>)> {
        self.space.element_under(pos).and_then(|(window, location)| {
            window
                .surface_under(pos - location.to_f64(), WindowSurfaceType::ALL)
                .map(|(s, p)| (s, (p + location).to_f64()))
        })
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
                        let sym = handle
                            .raw_latin_sym_or_raw_current_sym()
                            .unwrap_or_else(|| handle.modified_sym());
                        match bindings.get(&(m, sym.raw())) {
                            Some(b) if pressed => FilterResult::Intercept(*b),
                            _ => FilterResult::Forward,
                        }
                    },
                );
                if let Some(b) = hit {
                    self.push(3, [b, 0, 0, 0]);
                }
            }
            InputEvent::PointerMotionAbsolute { event, .. } => {
                let Some(output) = self.space.outputs().next().cloned() else {
                    return;
                };
                let Some(geo) = self.space.output_geometry(&output) else {
                    return;
                };
                let pos = event.position_transformed(geo.size) + geo.loc.to_f64();
                // during a Mod + button grab the window manager moves or resizes the window
                if self.grabbing {
                    self.push(9, [pos.x as i64, pos.y as i64, 0, 0]);
                    if let Some(pointer) = self.seat.get_pointer() {
                        let serial = SERIAL_COUNTER.next_serial();
                        pointer.motion(self, None, &MotionEvent { location: pos, serial, time: event.time_msec() });
                        pointer.frame(self);
                    }
                    return;
                }
                // entering another window: reported (the window manager may focus it)
                let at = self.window_at(pos);
                if at != self.hovered {
                    self.hovered = at;
                    if at != 0 {
                        self.push(7, [at, 0, 0, 0]);
                    }
                }
                let under = self.surface_under(pos);
                if let Some(pointer) = self.seat.get_pointer() {
                    let serial = SERIAL_COUNTER.next_serial();
                    let time = event.time_msec();
                    pointer.motion(self, under, &MotionEvent { location: pos, serial, time });
                    pointer.frame(self);
                }
            }
            InputEvent::PointerButton { event, .. } => {
                let Some(pointer) = self.seat.get_pointer() else {
                    return;
                };
                let serial = SERIAL_COUNTER.next_serial();
                let pos = pointer.current_location();
                // BTN_LEFT 0x110 → 1, BTN_RIGHT 0x111 → 3, BTN_MIDDLE 0x112 → 2
                let which = match event.button_code() {
                    0x110 => 1,
                    0x111 => 3,
                    0x112 => 2,
                    _ => 0,
                };
                if self.grabbing {
                    // the grab ends with the button: the clients never see either
                    if event.state() == ButtonState::Released {
                        self.grabbing = false;
                        self.push(10, [0, 0, 0, 0]);
                    }
                    return;
                }
                if event.state() == ButtonState::Pressed {
                    let id = self.window_at(pos);
                    // Mod + left / right button on a window: a move / resize grab
                    if id != 0 && (which == 1 || which == 3) && self.mods_now() == self.mod_bits {
                        self.grabbing = true;
                        self.push(8, [id, which, pos.x as i64, pos.y as i64]);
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
                let source = event.source();
                let amount = |axis| {
                    event
                        .amount(axis)
                        .unwrap_or_else(|| event.amount_v120(axis).unwrap_or(0.0) * 15.0 / 120.)
                };
                let mut frame = AxisFrame::new(event.time_msec()).source(source);
                for axis in [Axis::Horizontal, Axis::Vertical] {
                    let v = amount(axis);
                    if v != 0.0 {
                        frame = frame.value(axis, v);
                        if let Some(d) = event.amount_v120(axis) {
                            frame = frame.v120(axis, d as i32);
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
        self.space.refresh();
        self.popups.cleanup();
        let _ = self.dh.flush_clients();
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
    fn cursor_image(&mut self, _: &Seat<Self>, _: smithay::input::pointer::CursorImageStatus) {}
    fn focus_changed(&mut self, seat: &Seat<Self>, focused: Option<&WlSurface>) {
        let client = focused.and_then(|s| self.dh.get_client(s.id()).ok());
        set_data_device_focus(&self.dh, seat, client);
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
impl smithay::input::dnd::DndGrabHandler for Core {}
impl WaylandDndGrabHandler for Core {}
impl OutputHandler for Core {}

impl CompositorHandler for Core {
    fn compositor_state(&mut self) -> &mut CompositorState {
        &mut self.compositor_state
    }
    fn client_compositor_state<'a>(&self, client: &'a Client) -> &'a CompositorClientState {
        &client
            .get_data::<ClientState>()
            .expect("every client is inserted with a ClientState")
            .compositor_state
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
                .find(|w| w.toplevel().is_some_and(|t| t.wl_surface() == &root))
            {
                window.on_commit();
            }
        }
        // the initial configure of a toplevel; its size comes from the window manager's
        // `axrwl_set_geometry`, which usually arrived before this first commit
        if let Some(window) = self
            .space
            .elements()
            .find(|w| w.toplevel().is_some_and(|t| t.wl_surface() == surface))
            .cloned()
        {
            let sent = with_states(surface, |states| {
                states
                    .data_map
                    .get::<XdgToplevelSurfaceData>()
                    .and_then(|d| d.lock().ok().map(|d| d.initial_configure_sent))
                    .unwrap_or(true)
            });
            if !sent {
                if let Some(t) = window.toplevel() {
                    t.send_configure();
                }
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
        self.push(1, [id, 0, 0, 0]);
    }
    fn toplevel_destroyed(&mut self, surface: ToplevelSurface) {
        if let Some(id) = self.id_of(surface.wl_surface()) {
            if let Some(w) = self.windows.remove(&id) {
                self.space.unmap_elem(&w);
            }
            self.borders.remove(&id);
            if self.hovered == id {
                self.hovered = 0;
            }
            self.push(2, [id, 0, 0, 0]);
        }
    }
    fn new_popup(&mut self, surface: PopupSurface, _: PositionerState) {
        let _ = self.popups.track_popup(PopupKind::Xdg(surface));
    }
    fn reposition_request(&mut self, surface: PopupSurface, positioner: PositionerState, token: u32) {
        surface.with_pending_state(|state| {
            state.geometry = positioner.get_geometry();
            state.positioner = positioner;
        });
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

smithay::delegate_dispatch2!(Core);

// ─── setup ──────────────────────────────────────────────────────────────────────────────────────

fn new_core(event_loop: &mut EventLoop<'static, Core>, display: Display<Core>) -> Option<Core> {
    let dh = display.handle();
    let compositor_state = CompositorState::new::<Core>(&dh);
    let xdg_shell_state = XdgShellState::new::<Core>(&dh);
    let shm_state = ShmState::new::<Core>(&dh, vec![]);
    let output_manager_state = OutputManagerState::new_with_xdg_output::<Core>(&dh);
    let data_device_state = DataDeviceState::new::<Core>(&dh);
    let xdg_decoration_state = XdgDecorationState::new::<Core>(&dh);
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
        current: [0; 4],
        bindings: HashMap::new(),
        borders: HashMap::new(),
        mod_bits: 64,
        hovered: 0,
        grabbing: false,
        quit: false,
    })
}

/// A `w` x `h` output named `name`. `transform` is `Flipped180` for the winit window: a GL
/// framebuffer's rows run bottom-up, so drawn unflipped the desktop shows upside down.
fn new_output(core: &mut Core, w: i32, h: i32, name: &str, transform: Transform) -> Output {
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
    core.space.map_output(&output, (0, 0));
    core.output = Some(output.clone());
    core.push(4, [i64::from(w), i64::from(h), 0, 0]);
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
    let output = new_output(core, size.w, size.h, "winit", Transform::Flipped180);
    let mut damage = OutputDamageTracker::from_output(&output);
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
                core.push(4, [i64::from(size.w), i64::from(size.h), 0, 0]);
            }
            WinitEvent::Input(event) => core.input(event),
            WinitEvent::Redraw => {
                let size = backend.window_size();
                let borders = core.border_elements();
                if let Ok((renderer, mut fb)) = backend.bind() {
                    let _ = smithay::desktop::space::render_output::<
                        _,
                        SolidColorRenderElement,
                        _,
                        _,
                    >(
                        &output,
                        renderer,
                        &mut fb,
                        1.0,
                        0,
                        [&core.space],
                        &borders,
                        &mut damage,
                        [0.1, 0.1, 0.12, 1.0],
                    );
                }
                let _ = backend.submit(Some(&[Rectangle::from_size(size)]));
                let elapsed = core.start.elapsed();
                core.space.elements().for_each(|w| {
                    w.send_frame(&output, elapsed, Some(Duration::ZERO), |_, _| Some(output.clone()));
                });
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
    if headless == 1 {
        new_output(&mut core, w as i32, h as i32, "headless", Transform::Normal);
    } else if init_winit(&mut event_loop, &mut core).is_none() {
        return 0;
    }
    // SAFETY: set before any thread of ours reads the environment; the Axion program is single-
    // threaded at this point (its scheduler is not running)
    unsafe { std::env::set_var("WAYLAND_DISPLAY", &core.socket) };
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
/// 10 the grab ended.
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

/// Takes the key `keysym` with modifiers `mods` for the window manager: pressing it is reported
/// as event 3 with `binding`, and the focused client does not see it.
#[unsafe(no_mangle)]
pub extern "C" fn axrwl_bind_key(mods: i64, keysym: i64, binding: i64) -> i64 {
    with(0, |_, core| {
        core.bindings.insert((mods as u32, keysym as u32), binding);
        0
    })
}

/// Places window `id` at (`x`, `y`) with size `w` × `h` (the client is asked to resize).
#[unsafe(no_mangle)]
pub extern "C" fn axrwl_set_geometry(id: i64, x: i64, y: i64, w: i64, h: i64) -> i64 {
    with(0, |_, core| {
        let Some(window) = core.windows.get(&id).cloned() else {
            return 0;
        };
        core.space.map_element(window.clone(), (x as i32, y as i32), false);
        if let Some(t) = window.toplevel() {
            t.with_pending_state(|s| s.size = Some((w as i32, h as i32).into()));
            if t.is_initial_configure_sent() {
                t.send_pending_configure();
            }
        }
        1
    })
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
        let a = c(0);
        // premultiplied, as the renderer blends
        let color = [c(24) * a, c(16) * a, c(8) * a, a];
        let b = core.borders.entry(id).or_insert_with(|| Border {
            width: 0,
            color,
            sides: Default::default(),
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

/// The modifier bits of Mod (Shift 1, Ctrl 4, Alt 8, Logo 64): Mod + left / right button on a
/// window starts a move / resize grab (events 8, 9, 10).
#[unsafe(no_mangle)]
pub extern "C" fn axrwl_set_mod(bits: i64) -> i64 {
    with(0, |_, core| {
        core.mod_bits = bits as u32;
        1
    })
}

/// Gives window `id` the keyboard focus and raises it (0: no window has it).
#[unsafe(no_mangle)]
pub extern "C" fn axrwl_focus(id: i64) -> i64 {
    with(0, |_, core| {
        let serial = SERIAL_COUNTER.next_serial();
        let target = core.windows.get(&id).cloned();
        for w in core.space.elements() {
            w.set_activated(target.as_ref() == Some(w));
            if let Some(t) = w.toplevel() {
                if t.is_initial_configure_sent() {
                    t.send_pending_configure();
                }
            }
        }
        if let Some(w) = &target {
            core.space.raise_element(w, true);
        }
        let surface = target.and_then(|w| w.toplevel().map(|t| t.wl_surface().clone()));
        if let Some(k) = core.seat.get_keyboard() {
            k.set_focus(core, surface, serial);
        }
        1
    })
}

/// Asks window `id` to close.
#[unsafe(no_mangle)]
pub extern "C" fn axrwl_close(id: i64) -> i64 {
    with(0, |_, core| match core.windows.get(&id).and_then(|w| w.toplevel()) {
        Some(t) => {
            t.send_close();
            1
        }
        None => 0,
    })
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
    match std::process::Command::new("sh").arg("-c").arg(cmd).spawn() {
        Ok(_) => 1,
        Err(_) => 0,
    }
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
            .unwrap_or_default();
        match i {
            0 => i64::from(loc.x),
            1 => i64::from(loc.y),
            2 => i64::from(size.w),
            3 => i64::from(size.h),
            _ => -1,
        }
    })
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
        }
        *c.borrow_mut() = None;
    });
    0
}
