//! Running as the session on a TTY: libseat for the seat and VT switching, udev for the GPUs and
//! their hotplug, DRM/GBM/EGL for the screens (one `DrmCompositor` per connected connector, laid
//! out side by side), libinput for the keyboard, the mouse and the touchpad. A port of rwl's
//! `backend/udev.rs` without its effects; the fixes it learned the hard way are kept and noted.

use std::collections::HashMap;
use std::path::{Path, PathBuf};
use std::time::Duration;

use smithay::backend::allocator::Fourcc;
use smithay::backend::allocator::gbm::{GbmAllocator, GbmBufferFlags, GbmDevice};
use smithay::backend::drm::compositor::{DrmCompositor, FrameFlags};
use smithay::backend::drm::exporter::gbm::{GbmFramebufferExporter, NodeFilter};
use smithay::backend::drm::{DrmDevice, DrmDeviceFd, DrmEvent, DrmNode, NodeType};
use smithay::backend::egl::{EGLContext, EGLDisplay};
use smithay::backend::input::InputEvent;
use smithay::backend::libinput::{LibinputInputBackend, LibinputSessionInterface};
use smithay::backend::renderer::element::memory::MemoryRenderBufferRenderElement;
use smithay::backend::renderer::element::surface::{
    render_elements_from_surface_tree,
};
use smithay::backend::renderer::element::Kind;
use smithay::backend::renderer::gles::GlesRenderer;
use smithay::backend::renderer::ImportDma;
use smithay::reexports::wayland_server::Resource;
use smithay::backend::session::libseat::LibSeatSession;
use smithay::backend::session::{Event as SessionEvent, Session};
use smithay::backend::udev::{UdevBackend, UdevEvent};
use smithay::input::keyboard::KeyboardSource;
use smithay::input::pointer::{CursorImageStatus, CursorImageSurfaceData};
use smithay::output::{Mode, Output, PhysicalProperties, Subpixel};
use smithay::reexports::calloop::{EventLoop, LoopHandle};
use smithay::reexports::drm::control::{Device as _, ModeTypeFlags, connector, crtc};
use smithay::reexports::input::{self as libinput, AccelProfile};
use smithay::reexports::rustix::fs::OFlags;
use smithay::reexports::wayland_server::backend::GlobalId;
use smithay::utils::{DeviceFd, Point, Size};
use smithay::wayland::compositor::with_states;
use smithay::wayland::dmabuf::{DmabufFeedbackBuilder, DmabufGlobal};

use crate::Core;

type GbmDrmCompositor =
    DrmCompositor<GbmAllocator<DrmDeviceFd>, GbmFramebufferExporter<DrmDeviceFd>, (), DrmDeviceFd>;

use crate::scene::ScreenElement;

/// One connected connector on a GPU: its compositor, its `wl_output`.
struct Screen {
    compositor: GbmDrmCompositor,
    output: Output,
    connector: connector::Handle,
    _global: GlobalId,
    /// a frame was queued and its vblank has not come: no other may be queued until it does
    flip_pending: bool,
}

/// One GPU. (`screens` first: they are dropped before the device they flip on.)
struct Gpu {
    screens: HashMap<crtc::Handle, Screen>,
    drm: DrmDevice,
    gbm: GbmDevice<DrmDeviceFd>,
    renderer: GlesRenderer,
    /// the rounded-corner shaders, compiled on this GPU
    rounded: crate::rounded::RoundedCornerState,
}

/// The session backend's state, kept in `Core::udev`. (`gpus` before `session`: their surfaces
/// are torn down while the session still holds DRM master.)
pub struct Udev {
    gpus: HashMap<libc::dev_t, Gpu>,
    /// GPUs found while the session was not active yet, opened when it is
    pending: Vec<(libc::dev_t, PathBuf)>,
    session: LibSeatSession,
    libinput: libinput::Libinput,
    /// every input device, for the config's touchpad / mouse settings on a reload
    devices: Vec<libinput::Device>,
    dmabuf_global: Option<DmabufGlobal>,
    /// explicit sync (`wp_linux_drm_syncobj_manager_v1`), on the first GPU whose driver can
    /// wait on a timeline point with an eventfd: without it Chromium/Electron on NVIDIA
    /// flicker (the driver has no implicit sync to fall back on)
    pub(crate) syncobj: Option<smithay::wayland::drm_syncobj::DrmSyncobjState>,
    /// time spent suspended so far (the boot clock less the monotonic one), to notice a resume
    slept: Duration,
    /// when the gamma ramps are put back again (after a resume or a VT switch)
    regamma: Vec<std::time::Instant>,
    handle: LoopHandle<'static, Core>,
}

/// Starts the session: libseat, udev, libinput, registered with the event loop. The GPUs open
/// once the session is active (`activate`).
pub fn init(event_loop: &mut EventLoop<'static, Core>, core: &mut Core) -> Option<()> {
    let (session, notifier) = LibSeatSession::new()
        .map_err(|e| eprintln!("axrwl: no seat (libseat: is seatd or logind running?): {e}"))
        .ok()?;
    let seat = session.seat();
    // (Smithay consumes the session's first Enable itself: when it is already active, no
    // ActivateSession event follows — the GPUs are opened from an idle callback instead)
    let active = session.is_active();
    let udev = UdevBackend::new(&seat)
        .map_err(|e| eprintln!("axrwl: udev: {e}"))
        .ok()?;
    let pending = udev
        .device_list()
        .filter(|(_, p)| !left_alone(p))
        .map(|(id, p)| (id, p.to_owned()))
        .collect();
    let mut li = libinput::Libinput::new_with_udev(LibinputSessionInterface::from(session.clone()));
    if li.udev_assign_seat(&seat).is_err() {
        eprintln!("axrwl: libinput could not take seat {seat}");
        return None;
    }
    let handle = event_loop.handle();
    handle
        .insert_source(LibinputInputBackend::new(li.clone()), |mut event, (), core| {
            if let InputEvent::DeviceAdded { ref mut device } = event {
                configure_device(core, device);
            }
            core.input(event);
        })
        .ok()?;
    handle
        .insert_source(notifier, |event, (), core| match event {
            SessionEvent::PauseSession => pause(core),
            SessionEvent::ActivateSession => activate(core),
        })
        .ok()?;
    handle
        .insert_source(udev, |event, _, core| match event {
            UdevEvent::Added { device_id, path } => open_or_defer(core, device_id, path),
            UdevEvent::Changed { device_id } => scan(core, device_id),
            UdevEvent::Removed { device_id } => remove(core, device_id),
        })
        .ok()?;
    if active {
        handle.insert_idle(activate);
    }
    core.udev = Some(Udev {
        gpus: HashMap::new(),
        pending,
        session,
        libinput: li,
        devices: Vec::new(),
        dmabuf_global: None,
        syncobj: None,
        slept: slept(),
        regamma: Vec::new(),
        handle,
    });
    Some(())
}

/// Switching away (another VT, suspend): the held keys are released first — the input devices
/// close below, so their releases would never come and the focused window would repeat them —
/// then libinput lets its devices go, then the GPUs.
fn pause(core: &mut Core) {
    if let Some(kb) = core.seat.get_keyboard() {
        kb.release_source(core, KeyboardSource::MAIN);
    }
    let Some(u) = core.udev.as_mut() else { return };
    u.libinput.suspend();
    for gpu in u.gpus.values_mut() {
        gpu.drm.pause();
    }
}

/// Back on our VT (or first started): DRM master again, each compositor told to redo its
/// modeset (else it believes its last frame still shows and the screen stays black), the
/// GPUs found meanwhile opened, input back, everything drawn.
fn activate(core: &mut Core) {
    let Some(u) = core.udev.as_mut() else { return };
    let mut rescan = Vec::new();
    for (id, gpu) in &mut u.gpus {
        if gpu.drm.is_active() {
            continue;
        }
        if let Err(e) = gpu.drm.activate(false) {
            eprintln!("axrwl: DRM device back: {e}");
            continue;
        }
        for s in gpu.screens.values_mut() {
            let _ = s.compositor.reset_state();
            s.compositor.reset_buffers();
            // (the kernel drops a flip in flight when the session pauses)
            s.flip_pending = false;
        }
        rescan.push(*id);
    }
    let pending = std::mem::take(&mut u.pending);
    if u.libinput.resume().is_err() {
        eprintln!("axrwl: libinput did not resume");
    }
    for id in rescan {
        scan(core, id);
    }
    for (id, path) in pending {
        open_or_defer(core, id, path);
    }
    // (the modeset wiped the colour ramps a gamma client set: put back, and again a little later,
    // once the first frames are out)
    reapply_gamma(core);
    schedule_regamma(core);
    render_all(core);
}

/// The CRTC showing `output`, and its GPU's DRM device.
fn crtc_of<'a>(core: &'a Core, output: &Output) -> Option<(&'a DrmDevice, crtc::Handle)> {
    core.udev.as_ref()?.gpus.values().find_map(|g| {
        g.screens.iter().find(|(_, s)| &s.output == output).map(|(c, _)| (&g.drm, *c))
    })
}

/// The size of `output`'s gamma ramps (none: not a screen of ours on a TTY, or no ramps).
pub fn gamma_size(core: &Core, output: &Output) -> Option<u32> {
    let (drm, crtc) = crtc_of(core, output)?;
    drm.get_crtc(crtc).ok().map(|i| i.gamma_length()).filter(|n| *n > 0)
}

/// `output`'s ramps (red, green, blue one after the other) put on its CRTC.
pub fn set_gamma(core: &Core, output: &Output, ramp: &[u16]) -> Option<()> {
    let (drm, crtc) = crtc_of(core, output)?;
    let n = ramp.len() / 3;
    drm.set_gamma(crtc, &ramp[..n], &ramp[n..2 * n], &ramp[2 * n..3 * n]).ok()
}

/// A straight ramp again (the gamma client went).
pub fn restore_gamma(core: &Core, output: &Output) {
    let Some(n) = gamma_size(core, output).map(|n| n as usize) else { return };
    let line: Vec<u16> = (0..n).map(|i| if n == 1 { 0xffff } else { (i * 0xffff / (n - 1)) as u16 }).collect();
    let ramp = [line.as_slice(), line.as_slice(), line.as_slice()].concat();
    let _ = set_gamma(core, output, &ramp);
}

/// The time the machine spent suspended since it booted.
fn slept() -> Duration {
    let read = |clock| {
        let mut t = libc::timespec { tv_sec: 0, tv_nsec: 0 };
        // SAFETY: `t` is a valid timespec to write; the clocks exist on Linux
        unsafe { libc::clock_gettime(clock, &mut t) };
        Duration::new(t.tv_sec.max(0) as u64, t.tv_nsec.clamp(0, 999_999_999) as u32)
    };
    read(libc::CLOCK_BOOTTIME).saturating_sub(read(libc::CLOCK_MONOTONIC))
}

fn schedule_regamma(core: &mut Core) {
    let Some(u) = core.udev.as_mut() else { return };
    let now = std::time::Instant::now();
    u.regamma = vec![now + Duration::from_secs(1), now + Duration::from_secs(3)];
}

/// After each round: back from a suspend (the boot clock moved on without the monotonic one) —
/// no VT switch tells of it, and the GPU comes back with a straight ramp — the gamma clients'
/// ramps put back (gammastep's tint), now and twice more as the screens settle.
pub fn after_round(core: &mut Core) {
    let Some(u) = core.udev.as_mut() else { return };
    let now_slept = slept();
    let resumed = now_slept > u.slept + Duration::from_secs(1);
    u.slept = now_slept;
    let due = u.regamma.iter().any(|t| *t <= std::time::Instant::now());
    u.regamma.retain(|t| *t > std::time::Instant::now());
    if resumed {
        reapply_gamma(core);
        schedule_regamma(core);
    } else if due {
        reapply_gamma(core);
    }
}

/// `axrwl msg resume`: as after a suspend.
pub fn resumed(core: &mut Core) {
    // (the cursor timeout elapsed across the suspend: shown again, as rwl)
    core.cursor_activity();
    reapply_gamma(core);
    schedule_regamma(core);
}

fn reapply_gamma(core: &Core) {
    for (output, ramp) in &core.gamma_ramps {
        let _ = set_gamma(core, output, ramp);
    }
}

fn open_or_defer(core: &mut Core, id: libc::dev_t, path: PathBuf) {
    if left_alone(&path) {
        return;
    }
    if let Err(e) = open(core, id, &path) {
        // (not an error while the session is inactive: opened when it is)
        if core.udev.as_ref().is_some_and(|u| u.session.is_active()) {
            eprintln!("axrwl: GPU {}: {e}", path.display());
        }
        if let Some(u) = core.udev.as_mut() {
            u.pending.push((id, path));
        }
    }
}

/// A virtual KMS card (vkms) is no screen: it is left alone, free for a program to drive (axwl's
/// DRM tests), unless `AXRWL_VKMS` is set. Taken, it became a monitor nobody sees, beside the
/// real one, and the tests could not show anything on it.
fn left_alone(path: &Path) -> bool {
    if std::env::var_os("AXRWL_VKMS").is_some_and(|v| !v.is_empty()) {
        return false;
    }
    let Some(name) = path.file_name() else {
        return false;
    };
    let virt = std::fs::canonicalize(Path::new("/sys/class/drm").join(name))
        .is_ok_and(|p| p.components().any(|c| c.as_os_str() == "vkms"));
    if virt {
        eprintln!(
            "axrwl: {} is a virtual card (vkms): left alone (AXRWL_VKMS=1 drives it)",
            path.display()
        );
    }
    virt
}

/// Opens a GPU: its DRM node through the session, GBM, an EGL context and a GLES renderer, the
/// dmabuf global (once: without it Mesa cannot find the GPU and clients render in software),
/// its vblank events; then its connectors.
fn open(core: &mut Core, id: libc::dev_t, path: &Path) -> Result<(), String> {
    let Some(u) = core.udev.as_mut() else {
        return Err("no session".into());
    };
    // (opening EGL without DRM master can hang inside the driver)
    if !u.session.is_active() {
        return Err("the session is not active".into());
    }
    let fd = u
        .session
        .open(path, OFlags::RDWR | OFlags::CLOEXEC | OFlags::NOCTTY | OFlags::NONBLOCK)
        .map_err(|e| e.to_string())?;
    let fd = DrmDeviceFd::new(DeviceFd::from(fd));
    let (drm, notifier) = DrmDevice::new(fd.clone(), false).map_err(|e| e.to_string())?;
    if u.syncobj.is_none() && smithay::wayland::drm_syncobj::supports_syncobj_eventfd(&fd) {
        u.syncobj = Some(smithay::wayland::drm_syncobj::DrmSyncobjState::new::<Core>(&core.dh, fd.clone()));
    }
    let gbm = GbmDevice::new(fd).map_err(|e| e.to_string())?;
    // SAFETY: the EGL display and context are made over the GBM device held in `Gpu` for as
    // long as the renderer lives (as rwl)
    let mut renderer = unsafe {
        let egl = EGLDisplay::new(gbm.clone()).map_err(|e| e.to_string())?;
        let ctx = EGLContext::new(&egl).map_err(|e| e.to_string())?;
        GlesRenderer::new(ctx).map_err(|e| e.to_string())?
    };
    if u.dmabuf_global.is_none() {
        let formats: Vec<_> = renderer.dmabuf_formats().into_iter().collect();
        let node = DrmNode::from_dev_id(id)
            .ok()
            .and_then(|n| n.node_with_type(NodeType::Render))
            .and_then(Result::ok)
            .map_or(id, |n| n.dev_id());
        if let Ok(feedback) = DmabufFeedbackBuilder::new(node, formats).build() {
            u.dmabuf_global = Some(
                core.dmabuf_state
                    .create_global_with_default_feedback::<Core>(&core.dh, &feedback),
            );
        }
    }
    let Some(u) = core.udev.as_mut() else {
        return Err("no session".into());
    };
    u.gpus.insert(
        id,
        Gpu {
            screens: HashMap::new(),
            drm,
            gbm,
            rounded: crate::rounded::RoundedCornerState::init(&mut renderer),
            renderer,
        },
    );
    u.handle
        .insert_source(notifier, move |event, _, core| match event {
            DrmEvent::VBlank(crtc) => vblank(core, id, crtc),
            DrmEvent::Error(e) => eprintln!("axrwl: DRM: {e}"),
        })
        .map_err(|e| e.to_string())?;
    scan(core, id);
    Ok(())
}

fn remove(core: &mut Core, id: libc::dev_t) {
    let Some(u) = core.udev.as_mut() else { return };
    if let Some(gpu) = u.gpus.remove(&id) {
        for s in gpu.screens.values() {
            core.space.unmap_output(&s.output);
            output_gone(core, &s.output);
        }
    }
}

/// The GPU's connectors: a screen for each newly connected one (its preferred mode, a free
/// CRTC, placed right of the others), none left for a disconnected one.
fn scan(core: &mut Core, id: libc::dev_t) {
    let Some(u) = core.udev.as_mut() else { return };
    let Some(gpu) = u.gpus.get_mut(&id) else { return };
    let Ok(res) = gpu.drm.resource_handles() else { return };
    // disconnected: the screen goes
    let gone: Vec<crtc::Handle> = gpu
        .screens
        .iter()
        .filter(|(_, s)| {
            gpu.drm
                .get_connector(s.connector, false)
                .map_or(true, |c| c.state() != connector::State::Connected)
        })
        .map(|(c, _)| *c)
        .collect();
    let mut went = Vec::new();
    for c in gone {
        if let Some(s) = gpu.screens.remove(&c) {
            core.space.unmap_output(&s.output);
            went.push(s.output);
        }
    }
    for o in went {
        output_gone(core, &o);
    }
    let Some(u) = core.udev.as_mut() else { return };
    let Some(gpu) = u.gpus.get_mut(&id) else { return };
    let mut found = Vec::new();
    let mut claimed = std::collections::HashSet::new();
    for &conn in res.connectors() {
        let Ok(info) = gpu.drm.get_connector(conn, true) else { continue };
        if info.state() != connector::State::Connected
            || gpu.screens.values().any(|s| s.connector == conn)
        {
            continue;
        }
        let Some(mode) = info
            .modes()
            .iter()
            .find(|m| m.mode_type().contains(ModeTypeFlags::PREFERRED))
            .or_else(|| info.modes().first())
            .copied()
        else {
            continue;
        };
        let crtc = info
            .encoders()
            .iter()
            .filter_map(|&e| gpu.drm.get_encoder(e).ok())
            .flat_map(|e| res.filter_crtcs(e.possible_crtcs()))
            .find(|c| !gpu.screens.contains_key(c) && !claimed.contains(c));
        let Some(crtc) = crtc else { continue };
        claimed.insert(crtc);
        let name = format!("{}-{}", info.interface().as_str(), info.interface_id());
        found.push((conn, crtc, mode, name, info.size().unwrap_or((0, 0))));
    }
    for (conn, crtc, mode, name, (mm_w, mm_h)) in found {
        let (w, h) = (i32::from(mode.size().0), i32::from(mode.size().1));
        let wl_mode = Mode {
            size: (w, h).into(),
            refresh: mode.vrefresh() as i32 * 1000,
        };
        let output = Output::new(
            name.clone(),
            PhysicalProperties {
                size: (mm_w as i32, mm_h as i32).into(),
                subpixel: Subpixel::Unknown,
                make: "axrwl".into(),
                model: name.clone(),
                serial_number: String::new(),
            },
        );
        output.set_preferred(wl_mode);
        output.change_current_state(Some(wl_mode), None, None, None);
        let Some(u) = core.udev.as_mut() else { return };
        let Some(gpu) = u.gpus.get_mut(&id) else { return };
        let surface = match gpu.drm.create_surface(crtc, mode, &[conn]) {
            Ok(s) => s,
            Err(e) => {
                eprintln!("axrwl: {name}: {e}");
                continue;
            }
        };
        let allocator = GbmAllocator::new(
            gpu.gbm.clone(),
            GbmBufferFlags::RENDERING | GbmBufferFlags::SCANOUT,
        );
        let exporter = GbmFramebufferExporter::new(gpu.gbm.clone(), NodeFilter::All);
        let formats: Vec<_> = gpu.renderer.dmabuf_formats().into_iter().collect();
        let compositor = match DrmCompositor::new(
            &output,
            surface,
            None,
            allocator,
            exporter,
            [Fourcc::Argb8888, Fourcc::Xrgb8888],
            formats,
            Size::from((64u32, 64u32)),
            Some(gpu.gbm.clone()),
        ) {
            Ok(c) => c,
            Err(e) => {
                eprintln!("axrwl: {name}: {e}");
                continue;
            }
        };
        let global = output.create_global::<Core>(&core.dh);
        let Some(u) = core.udev.as_mut() else { return };
        let Some(gpu) = u.gpus.get_mut(&id) else { return };
        gpu.screens.insert(
            crtc,
            Screen {
                compositor,
                output: output.clone(),
                connector: conn,
                _global: global,
                flip_pending: false,
            },
        );
        // where its monitor rule puts it, else right of the screens already there; its scale and
        // rotation (`place_output` reports it)
        crate::place_output(core, &output);
        apply_vrr(core);
        // every screen is the window manager's (event 4); the pointer starts on the first
        if core.output.is_none() {
            core.output = Some(output.clone());
            if let Some(p) = core.seat.get_pointer() {
                p.set_location((f64::from(w) / 2.0, f64::from(h) / 2.0).into());
            }
        }
        core.report_output(&output);
        // the first frame: without it no vblank ever comes and the screen stays dark
        render(core, id, crtc);
    }
}

/// A screen went: the window manager is told (event 13), and it is forgotten as the first one.
fn output_gone(core: &mut Core, output: &Output) {
    let id = core.output_id(output);
    core.push(13, [id, 0, 0, 0]);
    if core.output.as_ref() == Some(output) {
        core.output = core.space.outputs().next().cloned();
    }
}

fn vblank(core: &mut Core, id: libc::dev_t, crtc: crtc::Handle) {
    if let Some(s) = core
        .udev
        .as_mut()
        .and_then(|u| u.gpus.get_mut(&id))
        .and_then(|g| g.screens.get_mut(&crtc))
    {
        s.flip_pending = false;
        if let Err(e) = s.compositor.frame_submitted() {
            eprintln!("axrwl: frame: {e}");
        }
    }
    render(core, id, crtc);
}

/// Every screen whose last frame is on the glass, after a round of events.
pub fn render_all(core: &mut Core) {
    let Some(u) = core.udev.as_ref() else { return };
    let screens: Vec<(libc::dev_t, crtc::Handle)> = u
        .gpus
        .iter()
        .flat_map(|(id, g)| g.screens.keys().map(|c| (*id, *c)))
        .collect();
    for (id, crtc) in screens {
        render(core, id, crtc);
    }
}

/// Draws a screen — the pointer, the borders, the windows — and queues the frame when anything
/// changed (`render_frame` tracks the damage); the windows on it are told they were shown. Not
/// while the GPU is paused (a DRM ioctl then can block in the kernel) nor while a flip is in
/// flight (a second one stalls the compositor).
fn render(core: &mut Core, id: libc::dev_t, crtc: crtc::Handle) {
    let output = {
        let Some(gpu) = core.udev.as_ref().and_then(|u| u.gpus.get(&id)) else { return };
        if !gpu.drm.is_active() {
            return;
        }
        match gpu.screens.get(&crtc) {
            Some(s) if !s.flip_pending => s.output.clone(),
            _ => return,
        }
    };
    let Some(geo) = core.space.output_geometry(&output) else { return };
    // (a frame can come between the window manager placing windows and the round's end: the
    // space's windows-per-screen brought up to date first, as rwl does before drawing)
    core.space.refresh();
    // rwl's render gate: the last frame kept while a tiled window catches up with its new size
    // (the windows still get their frame callbacks: some draw their resize only on one)
    if core.hold_frame(&output) {
        crate::frame_callbacks(core, &output);
        return;
    }
    let borders = core.border_elements(geo.loc);
    let pointer = core
        .seat
        .get_pointer()
        .map(|p| p.current_location())
        .unwrap_or_default()
        - geo.loc.to_f64();
    if let CursorImageStatus::Surface(s) = &core.cursor_status {
        if !s.is_alive() {
            core.cursor_status = CursorImageStatus::default_named();
        }
    }
    // hidden after rwl's cursor_timeout without pointer activity
    let status = if core.cursor_hidden { CursorImageStatus::Hidden } else { core.cursor_status.clone() };
    let name = match &status {
        CursorImageStatus::Named(icon) => icon.name().to_string(),
        _ => "default".into(),
    };
    let named = core.cursor_buffer(&name);
    let mon = core.output_id(&output);
    let tags = core.mon_tags.get(&mon).copied().unwrap_or(1);
    let elapsed = core.start.elapsed();
    let size = geo.size;
    // rwl's effects, a frame on (the slides, fades and zoom draw their next frame: a frame
    // differs from the last, so one more comes with the vblank)
    core.advance_fx();
    let zoom = core.fx.zoom(&core.input_cfg.effects);
    // rwl's VRR "ondemand": on while a window is fullscreen on this screen
    let fullscreen_here = core.modes.iter().any(|(id, m)| {
        *m == 3 && core.windows.get(id).is_some_and(|w| core.space.outputs_for_element(w).contains(&output))
    });
    let Core { udev, space, windows, pip, overview, overview_closing, input_cfg, wallpapers, borders: rings, pending_screencopy_frames: screencopy, fx, lock, locked, lock_surfaces, dnd_icon, .. } = core;
    let locked = *locked;
    let Some(gpu) = udev.as_mut().and_then(|u| u.gpus.get_mut(&id)) else { return };
    let Gpu { renderer, rounded, screens, .. } = gpu;
    let round = (input_cfg.corner_radius > 0)
        .then_some(crate::scene::Round { shaders: rounded, radius: input_cfg.corner_radius });
    let mut elems: Vec<ScreenElement> = Vec::new();
    // the pointer, on top: the window's own (a cursor surface), else the theme's arrow. Drawn
    // into the frame (Kind::Unspecified), not put on the GPU's cursor plane: on NVIDIA's driver
    // a cursor plane can take the image and show nothing
    match &status {
        CursorImageStatus::Hidden => {}
        CursorImageStatus::Surface(s) => {
            let hotspot = with_states(s, |st| {
                st.data_map
                    .get::<CursorImageSurfaceData>()
                    .and_then(|d| d.lock().ok().map(|a| a.hotspot))
                    .unwrap_or_default()
            });
            let at = (pointer - hotspot.to_f64()).to_physical(1.0).to_i32_round();
            elems.extend(
                render_elements_from_surface_tree(renderer, s, at, 1.0, 1.0, Kind::Unspecified)
                    .into_iter()
                    .map(ScreenElement::Surface),
            );
        }
        CursorImageStatus::Named(_) => {
            if let Some((buf, hotspot)) = &named {
                let at = (pointer - hotspot.to_f64()).to_physical(1.0);
                if let Ok(e) = MemoryRenderBufferRenderElement::from_buffer(
                    renderer,
                    at,
                    buf,
                    None,
                    None,
                    None,
                    Kind::Unspecified,
                ) {
                    elems.push(ScreenElement::Memory(e));
                }
            }
        }
    }
    // a dragged file's (or text's) icon, under the pointer
    if !locked {
        elems.extend(crate::dnd_icon_elements(renderer, dnd_icon.as_ref(), pointer));
    }
    if locked {
        // locked: the lock alone (no window, no bar, no wallpaper)
        elems.extend(crate::lock::scene(renderer, lock.as_ref(), lock_surfaces, &output, size));
    } else {
        elems.extend(crate::scene::screen_body(renderer, space, windows, pip.as_ref(), overview.as_ref().or(overview_closing.as_ref()), input_cfg, &output, size, round, fx, |renderer, round| match round {
            // the borders: rwl's rounded rings with rounded corners, else four strips each
            Some(r) => crate::border_rings(rings, windows, space, renderer, r, geo.loc, fx),
            None => borders.into_iter().map(ScreenElement::Solid).collect(),
        }));
        // the wallpaper, at the bottom
        elems.extend(
            crate::wallpaper::element(renderer, &input_cfg.wallpaper, wallpapers, tags, size)
                .map(ScreenElement::Memory),
        );
    }
    let Some(screen) = screens.get_mut(&crtc) else { return };
    if crate::config::rule_for(&input_cfg.monitor_rules, &output.name()).is_some_and(|r| r.vrr == crate::config::Vrr::OnDemand)
        && screen.compositor.vrr_enabled() != fullscreen_here
        && vrr_ok(&screen.compositor, screen.connector)
    {
        let _ = screen.compositor.use_vrr(fullscreen_here);
    }
    // under everything rwl's fullscreen_bg (what the startup zoom shows at the edges); black
    // while locked, and no screenshot then
    let bg = if locked { [0.0, 0.0, 0.0, 1.0] } else { input_cfg.fullscreen_bg };
    let want_shot = !locked && screencopy.iter().any(|f| f.output == output);
    // the frame drawn: whether it is unchanged, and (screenshots of this screen, rwl's) its
    // buffer to read back
    macro_rules! draw {
        ($elems:expr) => {
            match screen.compositor.render_frame(renderer, $elems, bg, FrameFlags::DEFAULT) {
                Ok(r) => {
                    let shot = match &r.primary_element {
                        smithay::backend::drm::compositor::PrimaryPlaneElement::Swapchain(e) if want_shot => {
                            use smithay::backend::allocator::dmabuf::AsDmabuf as _;
                            e.buffer().export().ok()
                        }
                        _ => None,
                    };
                    (r.is_empty, shot)
                }
                Err(e) => {
                    eprintln!("axrwl: render frame: {e}");
                    (true, None)
                }
            }
        };
    }
    // the screen's scale (its monitor rule) and rwl's startup zoom, as one rescale
    let (empty, shot) = match crate::scene::rescale(zoom, output.current_scale().fractional_scale(), size) {
        Some((origin, k)) => {
            let scaled: Vec<_> = elems
                .into_iter()
                .map(|e| smithay::backend::renderer::element::utils::RescaleRenderElement::from_element(e, origin, k))
                .collect();
            draw!(&scaled)
        }
        None => draw!(&elems),
    };
    if !empty {
        match screen.compositor.queue_frame(()) {
            Ok(()) => screen.flip_pending = true,
            Err(e) => eprintln!("axrwl: queue frame: {e}"),
        }
    }
    if let Some(mut dmabuf) = shot {
        use smithay::backend::renderer::Bind as _;
        match renderer.bind(&mut dmabuf) {
            Ok(target) => crate::screencopy::submit_screencopy_frames(
                renderer,
                &target,
                &output,
                screencopy,
                smithay::utils::Clock::<smithay::utils::Monotonic>::new().now(),
            ),
            Err(_) => crate::screencopy::fail_screencopy_frames(&output, screencopy),
        }
    } else {
        crate::screencopy::fail_screencopy_frames(&output, screencopy);
    }
    // the windows on it (and the pointer's surface) may draw their next frame
    space.elements().for_each(|w| {
        w.send_frame(&output, elapsed, Some(Duration::ZERO), |_, _| Some(output.clone()));
    });
    if let CursorImageStatus::Surface(s) = &status {
        smithay::desktop::utils::send_frames_surface_tree(s, &output, elapsed, None, |_, _| {
            Some(output.clone())
        });
    }
    crate::layer_frames(&output, elapsed);
    crate::lock::frames(lock_surfaces, &output, elapsed);
}

/// Whether VRR can be switched on this screen without a modeset.
fn vrr_ok(c: &GbmDrmCompositor, conn: connector::Handle) -> bool {
    matches!(c.vrr_supported(conn), Ok(smithay::backend::drm::VrrSupport::Supported))
}

/// rwl's VRR per screen (its monitor rule): on, off; "ondemand" follows fullscreen windows as
/// each frame is drawn.
pub fn apply_vrr(core: &mut Core) {
    let rules = core.input_cfg.monitor_rules.clone();
    let Some(u) = core.udev.as_mut() else { return };
    for gpu in u.gpus.values_mut() {
        for s in gpu.screens.values_mut() {
            let want = match crate::config::rule_for(&rules, &s.output.name()).map(|r| r.vrr) {
                Some(crate::config::Vrr::On) => true,
                Some(crate::config::Vrr::OnDemand) => continue,
                _ => false,
            };
            if s.compositor.vrr_enabled() != want && vrr_ok(&s.compositor, s.connector) {
                if let Err(e) = s.compositor.use_vrr(want) {
                    eprintln!("axrwl: {}: VRR: {e}", s.output.name());
                }
            }
        }
    }
}

/// A new input device: the config's touchpad or mouse settings, kept for a reload.
fn configure_device(core: &mut Core, device: &mut libinput::Device) {
    apply_device(device, &core.input_cfg);
    // a keyboard plugged in shows the locks as they are
    if device.has_capability(libinput::DeviceCapability::Keyboard) {
        if let Some(kb) = core.seat.get_keyboard() {
            device.led_update(leds_of(kb.led_state()));
        }
    }
    if let Some(u) = core.udev.as_mut() {
        u.devices.push(device.clone());
    }
}

/// The keyboards' Caps / Num / Scroll Lock lights as `leds` says (rwl's update_keyboard_leds).
pub fn set_leds(core: &mut Core, leds: smithay::input::keyboard::LedState) {
    let l = leds_of(leds);
    if let Some(u) = core.udev.as_mut() {
        for d in u.devices.iter_mut().filter(|d| d.has_capability(libinput::DeviceCapability::Keyboard)) {
            d.led_update(l);
        }
    }
}

fn leds_of(s: smithay::input::keyboard::LedState) -> libinput::Led {
    let mut l = libinput::Led::empty();
    if s.num == Some(true) {
        l |= libinput::Led::NUMLOCK;
    }
    if s.caps == Some(true) {
        l |= libinput::Led::CAPSLOCK;
    }
    if s.scroll == Some(true) {
        l |= libinput::Led::SCROLLLOCK;
    }
    l
}

/// The config's settings again on every input device (after a reload).
pub fn reconfigure_devices(core: &mut Core) {
    let cfg = core.input_cfg.clone();
    if let Some(u) = core.udev.as_mut() {
        for d in &mut u.devices {
            apply_device(d, &cfg);
        }
    }
}

fn apply_device(device: &mut libinput::Device, cfg: &crate::config::Input) {
    // a touchpad taps with fingers; anything else is a mouse
    let touchpad = device.config_tap_finger_count() > 0;
    let p = if touchpad { &cfg.touchpad } else { &cfg.mouse };
    if touchpad {
        let _ = device.config_tap_set_enabled(p.tap_to_click);
        let _ = device.config_tap_set_drag_enabled(p.tap_and_drag);
        let _ = device.config_tap_set_drag_lock_enabled(if p.drag_lock {
            libinput::DragLockState::EnabledTimeout
        } else {
            libinput::DragLockState::Disabled
        });
        let _ = device.config_tap_set_button_map(if p.tap_lmr {
            libinput::TapButtonMap::LeftMiddleRight
        } else {
            libinput::TapButtonMap::LeftRightMiddle
        });
    }
    // rwl's scroll_method / click_method ("" leaves the device's own)
    let scroll = match p.scroll_method.as_str() {
        "no_scroll" => Some(libinput::ScrollMethod::NoScroll),
        "two_finger" => Some(libinput::ScrollMethod::TwoFinger),
        "edge" => Some(libinput::ScrollMethod::Edge),
        "on_button_down" => Some(libinput::ScrollMethod::OnButtonDown),
        _ => None,
    };
    if let Some(m) = scroll.filter(|m| device.config_scroll_methods().contains(m)) {
        let _ = device.config_scroll_set_method(m);
    }
    let click = match p.click_method.as_str() {
        "button_areas" => Some(libinput::ClickMethod::ButtonAreas),
        "clickfinger" => Some(libinput::ClickMethod::Clickfinger),
        _ => None,
    };
    if let Some(m) = click.filter(|m| device.config_click_methods().contains(m)) {
        let _ = device.config_click_set_method(m);
    }
    if device.config_scroll_has_natural_scroll() {
        let _ = device.config_scroll_set_natural_scroll_enabled(p.natural_scrolling);
    }
    if device.config_left_handed_is_available() {
        let _ = device.config_left_handed_set(p.left_handed);
    }
    if device.config_middle_emulation_is_available() {
        let _ = device.config_middle_emulation_set_enabled(p.middle_button_emulation);
    }
    if device.config_dwt_is_available() {
        let _ = device.config_dwt_set_enabled(p.disable_while_typing);
    }
    if device.config_accel_is_available() {
        let profile = if p.accel_flat { AccelProfile::Flat } else { AccelProfile::Adaptive };
        let _ = device.config_accel_set_profile(profile);
        let _ = device.config_accel_set_speed(p.accel_speed);
    }
}

/// Switches to virtual terminal `vt` (Ctrl+Alt+F`vt`, or the `chvt` action).
pub fn change_vt(core: &mut Core, vt: i32) {
    if let Some(u) = core.udev.as_mut() {
        if let Err(e) = u.session.change_vt(vt) {
            eprintln!("axrwl: VT {vt}: {e}");
        }
    }
}

/// Before a commit that brings a dmabuf takes effect, waits (without blocking the compositor)
/// until the client's GPU has finished drawing into it: its explicit-sync acquire point when it
/// gave one, else the buffer's implicit fence (as Smithay's anvil). Without this a frame still
/// being drawn could be shown — a flicker. Only with a session (it needs the event loop).
pub fn pre_commit(core: &mut Core, surface: &smithay::reexports::wayland_server::protocol::wl_surface::WlSurface) {
    use smithay::reexports::calloop::Interest;
    use smithay::reexports::wayland_server::Resource as _;
    use smithay::wayland::compositor::{BufferAssignment, SurfaceAttributes, add_blocker, with_states};
    use smithay::wayland::drm_syncobj::DrmSyncobjCachedState;
    use smithay::wayland::compositor::CompositorHandler as _;
    let Some(handle) = core.udev.as_ref().map(|u| u.handle.clone()) else { return };
    let Some(client) = surface.client() else { return };
    let (acquire, dmabuf) = with_states(surface, |st| {
        let acquire = st.cached_state.get::<DrmSyncobjCachedState>().pending().acquire_point.clone();
        let dmabuf = match st.cached_state.get::<SurfaceAttributes>().pending().buffer.as_ref() {
            Some(BufferAssignment::NewBuffer(b)) => smithay::wayland::dmabuf::get_dmabuf(b).cloned().ok(),
            _ => None,
        };
        (acquire, dmabuf)
    });
    let Some(dmabuf) = dmabuf else { return };
    if let Some(point) = acquire {
        if let Ok((blocker, source)) = point.generate_blocker() {
            let c = client.clone();
            let ok = handle.insert_source(source, move |_, _, core| {
                let dh = core.dh.clone();
                core.client_compositor_state(&c).blocker_cleared(core, &dh);
                Ok(())
            });
            if ok.is_ok() {
                add_blocker(surface, blocker);
                return;
            }
        }
    }
    if let Ok((blocker, source)) = dmabuf.generate_blocker(Interest::READ) {
        let ok = handle.insert_source(source, move |_, _, core| {
            let dh = core.dh.clone();
            core.client_compositor_state(&client).blocker_cleared(core, &dh);
            Ok(())
        });
        if ok.is_ok() {
            add_blocker(surface, blocker);
        }
    }
}

/// A dmabuf a client made, imported on the first GPU (the one the dmabuf global names).
pub fn import_dmabuf(core: &mut Core, dmabuf: &smithay::backend::allocator::dmabuf::Dmabuf) -> bool {
    core.udev
        .as_mut()
        .and_then(|u| u.gpus.values_mut().next())
        .is_some_and(|g| g.renderer.import_dmabuf(dmabuf, None).is_ok())
}

/// The bounds the pointer stays in: every screen together (the outputs' bounding box).
pub fn pointer_bounds(core: &Core) -> Option<(Point<f64, smithay::utils::Logical>, Point<f64, smithay::utils::Logical>)> {
    let gs: Vec<_> = core.space.outputs().filter_map(|o| core.space.output_geometry(o)).collect();
    if gs.is_empty() {
        return None;
    }
    let x0 = gs.iter().map(|g| g.loc.x).min()?;
    let y0 = gs.iter().map(|g| g.loc.y).min()?;
    let x1 = gs.iter().map(|g| g.loc.x + g.size.w).max()?;
    let y1 = gs.iter().map(|g| g.loc.y + g.size.h).max()?;
    Some(((f64::from(x0), f64::from(y0)).into(), (f64::from(x1 - 1), f64::from(y1 - 1)).into()))
}
