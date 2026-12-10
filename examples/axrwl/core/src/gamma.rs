//! rwl's wlr gamma control (handlers/gamma_control.rs): gammastep, wlsunset and the like set
//! each screen's colour ramps. Only on a TTY (the ramps are the CRTC's, `udev.rs`); in a window
//! or headless a control fails at once. One client per screen; its ramps are put back after a
//! VT switch (the modeset wipes them) and taken off (a straight ramp) when it goes.

use std::io::Read as _;

use smithay::output::Output;
use smithay::reexports::wayland_protocols_wlr::gamma_control::v1::server::{
    zwlr_gamma_control_manager_v1::{self, ZwlrGammaControlManagerV1},
    zwlr_gamma_control_v1::{self, ZwlrGammaControlV1},
};
use smithay::reexports::wayland_server::backend::ClientId;
use smithay::reexports::wayland_server::{Client, DataInit, DisplayHandle, New};
use smithay::wayland::{Dispatch2, GlobalDispatch2};

use crate::Core;

pub struct GammaManagerData;

impl GlobalDispatch2<ZwlrGammaControlManagerV1, Core> for GammaManagerData {
    fn bind(
        &self,
        _: &mut Core,
        _: &DisplayHandle,
        _: &Client,
        resource: New<ZwlrGammaControlManagerV1>,
        data_init: &mut DataInit<'_, Core>,
    ) {
        data_init.init(resource, Self);
    }
}

impl Dispatch2<ZwlrGammaControlManagerV1, Core> for GammaManagerData {
    fn request(
        &self,
        core: &mut Core,
        _: &Client,
        _: &ZwlrGammaControlManagerV1,
        request: zwlr_gamma_control_manager_v1::Request,
        _: &DisplayHandle,
        data_init: &mut DataInit<'_, Core>,
    ) {
        let zwlr_gamma_control_manager_v1::Request::GetGammaControl { id, output } = request else {
            return;
        };
        let output = Output::from_resource(&output);
        // (one client per screen; none on a screen without a CRTC: in a window, headless)
        let size = output
            .as_ref()
            .filter(|o| !core.gamma.contains_key(*o))
            .and_then(|o| crate::udev::gamma_size(core, o));
        let ctrl = data_init.init(id, GammaControlData { output: output.clone().filter(|_| size.is_some()) });
        match (output, size) {
            (Some(o), Some(n)) => {
                ctrl.gamma_size(n);
                core.gamma.insert(o, ctrl);
            }
            _ => ctrl.failed(),
        }
    }
}

pub struct GammaControlData {
    output: Option<Output>,
}

impl Dispatch2<ZwlrGammaControlV1, Core> for GammaControlData {
    fn request(
        &self,
        core: &mut Core,
        _: &Client,
        resource: &ZwlrGammaControlV1,
        request: zwlr_gamma_control_v1::Request,
        _: &DisplayHandle,
        _: &mut DataInit<'_, Core>,
    ) {
        let zwlr_gamma_control_v1::Request::SetGamma { fd } = request else { return };
        let Some(output) = &self.output else { return };
        if apply(core, output, fd).is_none() {
            resource.failed();
        }
    }

    fn destroyed(&self, core: &mut Core, _: ClientId, _: &ZwlrGammaControlV1) {
        if let Some(output) = &self.output {
            core.gamma.remove(output);
            core.gamma_ramps.remove(output);
            crate::udev::restore_gamma(core, output);
        }
    }
}

/// The ramps in `fd` — exactly 3 × the CRTC's size of native-endian u16, red then green then
/// blue (read no further than that and a byte: a longer one is refused) — put on the screen.
fn apply(core: &mut Core, output: &Output, fd: std::os::fd::OwnedFd) -> Option<()> {
    let n = crate::udev::gamma_size(core, output)? as usize;
    let bytes = n.checked_mul(6).filter(|b| *b > 0)?;
    let mut data = Vec::with_capacity(bytes + 1);
    std::fs::File::from(fd).take(bytes as u64 + 1).read_to_end(&mut data).ok()?;
    if data.len() != bytes {
        return None;
    }
    let ramp: Vec<u16> = data.chunks_exact(2).map(|b| u16::from_ne_bytes([b[0], b[1]])).collect();
    crate::udev::set_gamma(core, output, &ramp)?;
    core.gamma_ramps.insert(output.clone(), ramp);
    Some(())
}
