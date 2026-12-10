//! rwl's wallpaper (`features/shell/wallpaper.rs`): each screen shows, below everything, the image
//! of the lowest viewed tag that has one (`wallpaper.tags[i]`), else `wallpaper.default`, laid out
//! by `wallpaper.mode` (fill, fit, stretch, center). Images are decoded on a thread (png, jpeg)
//! and kept; a screen waiting for one shows the background colour meanwhile.

use std::collections::HashMap;

use smithay::backend::allocator::Fourcc;
use smithay::backend::renderer::element::Kind;
use smithay::backend::renderer::element::memory::{MemoryRenderBuffer, MemoryRenderBufferRenderElement};
use smithay::backend::renderer::gles::GlesRenderer;
use smithay::reexports::calloop::channel::{Event, Sender, channel};
use smithay::reexports::calloop::LoopHandle;
use smithay::utils::{Logical, Point, Rectangle, Size, Transform};

use crate::Core;

#[derive(Clone, Copy, Debug, Default, PartialEq, Eq)]
pub enum Mode {
    #[default]
    Fill,
    Fit,
    Stretch,
    Center,
}

impl Mode {
    pub fn parse(s: &str) -> Self {
        match s {
            "fit" => Mode::Fit,
            "stretch" => Mode::Stretch,
            "center" => Mode::Center,
            _ => Mode::Fill,
        }
    }
}

/// The config's `wallpaper` table: `tags[i]` for tag i + 1, the default, the mode.
#[derive(Clone, Debug, Default)]
pub struct Settings {
    pub tags: Vec<Option<String>>,
    pub default: Option<String>,
    pub mode: Mode,
}

impl Settings {
    /// The image for the viewed tags `tags`.
    fn path_for(&self, tags: i64) -> Option<&str> {
        self.tags
            .iter()
            .enumerate()
            .take(62)
            .find(|(i, p)| tags & (1 << i) != 0 && p.is_some())
            .and_then(|(_, p)| p.as_deref())
            .or(self.default.as_deref())
    }

    fn all(&self) -> impl Iterator<Item = &String> {
        self.tags.iter().flatten().chain(self.default.iter())
    }
}

/// The images decoded so far (by path), those being decoded, those that failed.
#[derive(Default)]
pub struct Cache {
    loaded: HashMap<String, (MemoryRenderBuffer, (i32, i32))>,
    pending: Vec<String>,
    failed: Vec<String>,
    tx: Option<Sender<(String, Option<(Vec<u8>, (i32, i32))>)>>,
}

/// The decoder's results come back on the event loop.
pub fn init(handle: &LoopHandle<'static, Core>, core: &mut Core) {
    let (tx, rx) = channel::<(String, Option<(Vec<u8>, (i32, i32))>)>();
    core.wallpapers.tx = Some(tx);
    let _ = handle.insert_source(rx, |event, (), core| {
        let Event::Msg((path, img)) = event else { return };
        let c = &mut core.wallpapers;
        c.pending.retain(|p| *p != path);
        match img {
            Some((rgba, size)) => {
                let buf = MemoryRenderBuffer::from_slice(&rgba, Fourcc::Abgr8888, size, 1, Transform::Normal, None);
                c.loaded.insert(path, (buf, size));
            }
            None => c.failed.push(path),
        }
    });
}

/// Every image of the config decoded ahead (after a config load).
pub fn preload(core: &mut Core) {
    let paths: Vec<String> = core.input_cfg.wallpaper.all().cloned().collect();
    core.wallpapers.failed.clear();
    for p in paths {
        request(&mut core.wallpapers, p);
    }
}

/// One image decoded ahead (rwl's `rwl.preload` from a hook).
pub fn preload_path(core: &mut Core, path: &str) {
    request(&mut core.wallpapers, path.to_owned());
}

fn request(c: &mut Cache, path: String) {
    if c.loaded.contains_key(&path) || c.pending.contains(&path) || c.failed.contains(&path) {
        return;
    }
    let Some(tx) = c.tx.clone() else { return };
    c.pending.push(path.clone());
    std::thread::spawn(move || {
        let resolved = match path.strip_prefix("~/") {
            Some(rest) => format!("{}/{rest}", std::env::var("HOME").unwrap_or_default()),
            None => path.clone(),
        };
        let img = match image::open(&resolved) {
            Ok(img) => {
                let img = img.into_rgba8();
                let size = (img.width() as i32, img.height() as i32);
                Some((img.into_raw(), size))
            }
            Err(e) => {
                eprintln!("axrwl: wallpaper {resolved}: {e}");
                None
            }
        };
        let _ = tx.send((path, img));
    });
}

/// The wallpaper of a screen `size` large viewing `tags` (rwl's placement per mode).
pub fn element(
    renderer: &mut GlesRenderer,
    settings: &Settings,
    cache: &mut Cache,
    tags: i64,
    size: Size<i32, Logical>,
) -> Option<MemoryRenderBufferRenderElement<GlesRenderer>> {
    let path = settings.path_for(tags)?.to_string();
    let Some((buf, (iwi, ihi))) = cache.loaded.get(&path) else {
        request(cache, path);
        return None;
    };
    let (ow, oh) = (f64::from(size.w), f64::from(size.h));
    let (iw, ih) = (f64::from(*iwi), f64::from(*ihi));
    if ow <= 0.0 || oh <= 0.0 || iw <= 0.0 || ih <= 0.0 {
        return None;
    }
    let sz = |w: f64, h: f64| Size::<i32, Logical>::from((w.round() as i32, h.round() as i32));
    let (loc, src, dst): (Point<f64, _>, Option<Rectangle<f64, Logical>>, Size<i32, Logical>) = match settings.mode {
        Mode::Stretch => ((0.0, 0.0).into(), None, sz(ow, oh)),
        Mode::Fill => {
            let aspect = ow / oh;
            let (sx, sy, sw, sh) = if iw / ih > aspect {
                let sw = ih * aspect;
                ((iw - sw) / 2.0, 0.0, sw, ih)
            } else {
                let sh = iw / aspect;
                (0.0, (ih - sh) / 2.0, iw, sh)
            };
            ((0.0, 0.0).into(), Some(Rectangle::new((sx, sy).into(), (sw, sh).into())), sz(ow, oh))
        }
        Mode::Fit => {
            let s = (ow / iw).min(oh / ih);
            let (dw, dh) = (iw * s, ih * s);
            (((ow - dw) / 2.0, (oh - dh) / 2.0).into(), None, sz(dw, dh))
        }
        Mode::Center => (((ow - iw) / 2.0, (oh - ih) / 2.0).into(), None, sz(iw, ih)),
    };
    MemoryRenderBufferRenderElement::from_buffer(renderer, loc, buf, None, src, Some(dst), Kind::Unspecified).ok()
}
