//! What a screen shows, the same on a TTY (`udev.rs`) and in a window: from the top, the pointer
//! (on a TTY), the overview, the picture-in-picture, the windows' borders, then the windows and
//! the layer surfaces (the bar) as the space lays them out. Pip and the overview are rwl's
//! (`features/windows/pip.rs`, `overview/`), placed relative to the screen being drawn.

use smithay::wayland::seat::WaylandFocus;
use smithay::backend::renderer::element::Id;
use smithay::backend::renderer::element::Kind;
use smithay::backend::renderer::element::memory::MemoryRenderBufferRenderElement;
use smithay::backend::renderer::element::solid::SolidColorRenderElement;
use smithay::backend::renderer::element::surface::WaylandSurfaceRenderElement;
use smithay::backend::renderer::element::utils::{
    ConstrainAlign, ConstrainScaleBehavior, CropRenderElement, RelocateRenderElement,
    RescaleRenderElement,
};
use smithay::backend::renderer::gles::GlesRenderer;
use smithay::backend::renderer::utils::CommitCounter;
use smithay::desktop::space::{
    ConstrainBehavior, ConstrainReference, SpaceRenderElements, constrain_space_element,
};
use smithay::desktop::{Space, Window, layer_map_for_output};
use smithay::output::Output;
use smithay::utils::{Logical, Physical, Point, Rectangle, Size};

use crate::config::Input;
use crate::effects::Fx;
use crate::rounded::{RoundedBorderElem, RoundedCornerState, RoundedElem};
use smithay::backend::renderer::element::surface::render_elements_from_surface_tree;
use smithay::desktop::PopupManager;
use smithay::wayland::shell::wlr_layer::Layer;

/// A window drawn scaled into a box (pip, the overview's cells).
pub type Thumb =
    CropRenderElement<RelocateRenderElement<RescaleRenderElement<WaylandSurfaceRenderElement<GlesRenderer>>>>;

smithay::backend::renderer::element::render_elements! {
    pub ScreenElement<=GlesRenderer>;
    Space=SpaceRenderElements<GlesRenderer, WaylandSurfaceRenderElement<GlesRenderer>>,
    Surface=WaylandSurfaceRenderElement<GlesRenderer>,
    Solid=SolidColorRenderElement,
    Memory=MemoryRenderBufferRenderElement<GlesRenderer>,
    Thumb=Thumb,
    Rounded=RoundedElem<WaylandSurfaceRenderElement<GlesRenderer>>,
    RoundedThumb=RoundedElem<Thumb>,
    RoundedBorder=RoundedBorderElem,
}

/// Rounded corners in use: the shaders compiled on this renderer and the radius (rwl's
/// `windows.corner_radius`, > 0).
#[derive(Clone, Copy)]
pub struct Round<'a> {
    pub shaders: &'a RoundedCornerState,
    pub radius: u32,
}

impl Round<'_> {
    /// The rounded-corner shader, when it compiled.
    fn corner(&self) -> Option<&smithay::backend::renderer::gles::GlesTexProgram> {
        self.shaders.corner_shader.as_ref()
    }
}

/// A thumbnail (`rect` its box) rounded like a window.
fn round_thumb(t: Thumb, rect: Rectangle<i32, Logical>, round: Option<Round<'_>>) -> ScreenElement {
    match round.and_then(|r| r.corner().map(|p| (p.clone(), r.radius))) {
        Some((program, radius)) => ScreenElement::RoundedThumb(RoundedElem {
            inner: t,
            corner_x: rect.loc.x as f32,
            corner_y: rect.loc.y as f32,
            corner_w: rect.size.w as f32,
            corner_h: rect.size.h as f32,
            corner_r: radius as f32,
            program,
        }),
        None => ScreenElement::Thumb(t),
    }
}

/// Picture-in-picture: window `window` shown scaled in a corner of `output` (0 top-left, 1
/// top-right, 2 bottom-right, 3 bottom-left — `move_pip` turns clockwise), over everything.
pub struct Pip {
    pub window: i64,
    pub output: Output,
    pub corner: u8,
    ids: [Id; 4],
    bg: Id,
    counter: CommitCounter,
}

impl Pip {
    pub fn new(window: i64, output: Output, corner: u8) -> Self {
        Pip {
            window,
            output,
            corner,
            ids: std::array::from_fn(|_| Id::new()),
            bg: Id::new(),
            counter: CommitCounter::default(),
        }
    }

    pub fn next_corner(&mut self) {
        self.corner = (self.corner + 1) % 4;
        self.counter.increment();
    }
}

/// The overview: the windows chosen by the window manager in a grid of cells over `output`'s
/// area, each with a hint to type; `typed` the hint typed so far, `hovered` the cell under the
/// pointer, `selected` the one the arrows reached.
pub struct Overview {
    pub cells: Vec<Cell>,
    pub output: Output,
    pub typed: String,
    pub hovered: Option<usize>,
    pub selected: Option<usize>,
    backdrop: Id,
    counter: CommitCounter,
}

pub struct Cell {
    pub window: i64,
    /// in the output's coordinates
    pub target: Rectangle<i32, Logical>,
    pub hint: String,
    ids: [Id; 4],
}

impl Overview {
    /// rwl's grid: √n columns, the cells sharing the area less `padding` around and between them;
    /// hints from `hint_keys`, two characters each when there are more windows than keys.
    pub fn new(windows: &[i64], output: Output, cfg: &Input) -> Option<Self> {
        let n = windows.len();
        if n == 0 {
            return None;
        }
        let work = layer_map_for_output(&output).non_exclusive_zone();
        let pad = cfg.overview.padding as i32;
        let cols = (n as f64).sqrt().ceil().max(1.0) as usize;
        let rows = n.div_ceil(cols).max(1);
        let cw = ((work.size.w - pad) / cols as i32 - pad).max(1);
        let ch = ((work.size.h - pad) / rows as i32 - pad).max(1);
        let hints = hints(n, &cfg.overview.hint_keys);
        let cells = windows
            .iter()
            .enumerate()
            .map(|(i, &window)| {
                let (col, row) = ((i % cols) as i32, (i / cols) as i32);
                Cell {
                    window,
                    target: Rectangle::new(
                        (work.loc.x + pad + (cw + pad) * col, work.loc.y + pad + (ch + pad) * row).into(),
                        (cw, ch).into(),
                    ),
                    hint: hints.get(i).cloned().unwrap_or_default(),
                    ids: std::array::from_fn(|_| Id::new()),
                }
            })
            .collect();
        Some(Overview {
            cells,
            output,
            typed: String::new(),
            hovered: None,
            selected: None,
            backdrop: Id::new(),
            counter: CommitCounter::default(),
        })
    }

    pub fn changed(&mut self) {
        self.counter.increment();
    }

    /// The cell at `pos` (in the output's coordinates).
    pub fn cell_at(&self, pos: Point<i32, Logical>) -> Option<usize> {
        self.cells.iter().position(|c| c.target.contains(pos))
    }
}

fn hints(n: usize, keys: &str) -> Vec<String> {
    let chars: Vec<char> = keys.chars().collect();
    if chars.is_empty() {
        return vec![String::new(); n];
    }
    if n <= chars.len() {
        return chars.iter().take(n).map(ToString::to_string).collect();
    }
    let mut out = Vec::with_capacity(n);
    'outer: for &a in &chars {
        for &b in &chars {
            out.push(format!("{a}{b}"));
            if out.len() == n {
                break 'outer;
            }
        }
    }
    out
}

/// The four strips of a `bw`-wide ring around `rect`.
fn ring(ids: &[Id; 4], rect: Rectangle<i32, Logical>, bw: i32, color: [f32; 4], counter: CommitCounter) -> Vec<ScreenElement> {
    if bw <= 0 || color[3] <= 0.001 {
        return Vec::new();
    }
    let strips = [
        Rectangle::new((rect.loc.x - bw, rect.loc.y - bw).into(), (rect.size.w + bw * 2, bw).into()),
        Rectangle::new((rect.loc.x - bw, rect.loc.y + rect.size.h).into(), (rect.size.w + bw * 2, bw).into()),
        Rectangle::new((rect.loc.x - bw, rect.loc.y).into(), (bw, rect.size.h).into()),
        Rectangle::new((rect.loc.x + rect.size.w, rect.loc.y).into(), (bw, rect.size.h).into()),
    ];
    strips
        .into_iter()
        .enumerate()
        .map(|(i, r): (usize, Rectangle<i32, Logical>)| {
            let geo: Rectangle<i32, Physical> = Rectangle::new((r.loc.x, r.loc.y).into(), (r.size.w, r.size.h).into());
            ScreenElement::Solid(SolidColorRenderElement::new(ids[i].clone(), geo, counter, color, Kind::Unspecified))
        })
        .collect()
}

/// A `bw`-wide ring around a thumbnail's box `rect` (pip, an overview cell): with rounded corners
/// rwl's rounded ring (its inner corners the thumbnail's radius, rwl's `rounded_thumb_ring`), else
/// the four strips.
fn thumb_ring(
    renderer: &mut GlesRenderer,
    round: Option<Round<'_>>,
    ids: &[Id; 4],
    rect: Rectangle<i32, Logical>,
    bw: i32,
    color: [f32; 4],
    counter: CommitCounter,
) -> Vec<ScreenElement> {
    if bw <= 0 || color[3] <= 0.001 {
        return Vec::new();
    }
    let Some((program, r)) = round.and_then(|r| r.shaders.border_shader.clone().map(|p| (p, r))) else {
        return ring(ids, rect, bw, color, counter);
    };
    let outer: Rectangle<i32, Logical> =
        Rectangle::new((rect.loc.x - bw, rect.loc.y - bw).into(), (rect.size.w + 2 * bw, rect.size.h + 2 * bw).into());
    let Ok(inner) = MemoryRenderBufferRenderElement::from_buffer(
        renderer,
        (f64::from(outer.loc.x), f64::from(outer.loc.y)),
        &r.shaders.dummy_border_buffer,
        None,
        None,
        Some(outer.size),
        Kind::Unspecified,
    ) else {
        return ring(ids, rect, bw, color, counter);
    };
    let radius = r.radius as f32;
    vec![ScreenElement::RoundedBorder(RoundedBorderElem {
        id: ids[0].clone(),
        commit: counter,
        inner,
        outer_x: outer.loc.x as f32,
        outer_y: outer.loc.y as f32,
        outer_w: outer.size.w as f32,
        outer_h: outer.size.h as f32,
        bw: bw as f32,
        radius_outer: radius + bw as f32,
        radius_inner: radius,
        color,
        program,
    })]
}

fn fit() -> ConstrainBehavior {
    ConstrainBehavior {
        reference: ConstrainReference::BoundingBox,
        behavior: ConstrainScaleBehavior::Fit,
        align: ConstrainAlign::CENTER,
    }
}

/// The overview and pip elements on `output`, front first.
pub fn extras(
    renderer: &mut GlesRenderer,
    windows: &std::collections::HashMap<i64, Window>,
    pip: Option<&Pip>,
    overview: Option<&Overview>,
    cfg: &Input,
    output: &Output,
    size: Size<i32, Logical>,
    round: Option<Round<'_>>,
) -> Vec<ScreenElement> {
    let mut out = Vec::new();
    if let Some(ov) = overview.filter(|o| &o.output == output) {
        let o = &cfg.overview;
        let active = |i: usize, c: &Cell| {
            if ov.typed.is_empty() {
                ov.hovered == Some(i) || ov.selected == Some(i)
            } else {
                c.hint.starts_with(&ov.typed)
            }
        };
        for (i, cell) in ov.cells.iter().enumerate() {
            let Some(w) = windows.get(&cell.window) else { continue };
            let (color, px) = if active(i, cell) {
                (o.highlight_color, o.highlight_px as i32)
            } else {
                (o.border_color, o.border_px as i32)
            };
            out.extend(thumb_ring(renderer, round, &cell.ids, cell.target, px, color, ov.counter));
            if !cell.hint.is_empty() {
                let faded = !ov.typed.is_empty() && !cell.hint.starts_with(&ov.typed);
                let k = if faded { 0.4 } else { 1.0 };
                let bg = [0.0, 0.0, 0.0, 0.85 * k];
                let fg = [o.highlight_color[0], o.highlight_color[1], o.highlight_color[2], o.highlight_color[3] * k];
                let at: Point<i32, Physical> = (cell.target.loc.x, cell.target.loc.y).into();
                if let Some(e) = crate::hintfont::hint_badge(renderer, &cell.hint, at, bg, fg, 1.0) {
                    out.push(ScreenElement::Memory(e));
                }
            }
            out.extend(
                constrain_space_element(renderer, w, cell.target.loc, 1.0, 1.0, cell.target, fit())
                    .map(|t| round_thumb(t, cell.target, round)),
            );
        }
        // the dimmed backdrop over the screen
        out.push(ScreenElement::Solid(SolidColorRenderElement::new(
            ov.backdrop.clone(),
            Rectangle::from_size((size.w, size.h).into()),
            ov.counter,
            o.dim,
            Kind::Unspecified,
        )));
    }
    if let Some(p) = pip.filter(|p| &p.output == output) {
        if let Some(w) = windows.get(&p.window) {
            let ws = w.geometry().size;
            let c = &cfg.pip;
            if ws.w > 0 && ws.h > 0 {
                let (width, margin) = (c.width as i32, c.margin as i32);
                let max_w = (size.w - margin * 2).max(1);
                let max_h = (size.h - margin * 2).max(1);
                let mut bw = width.clamp(1, max_w);
                let mut bh = (bw * ws.h / ws.w).max(1);
                if bh > max_h {
                    bh = max_h;
                    bw = (bh * ws.w / ws.h).clamp(1, max_w);
                }
                let (l, r) = (margin, size.w - margin - bw);
                let (t, b) = (margin, size.h - margin - bh);
                let (x, y) = match p.corner {
                    0 => (l, t),
                    1 => (r, t),
                    2 => (r, b),
                    _ => (l, b),
                };
                let rect: Rectangle<i32, Logical> = Rectangle::new((x, y).into(), (bw, bh).into());
                out.extend(thumb_ring(renderer, round, &p.ids, rect, c.border_px as i32, c.border_color, p.counter));
                out.extend(
                    constrain_space_element(renderer, w, rect.loc, 1.0, 1.0, rect, fit())
                        .map(|t| round_thumb(t, rect, round)),
                );
                out.push(ScreenElement::Solid(SolidColorRenderElement::new(
                    p.bg.clone(),
                    Rectangle::new((x, y).into(), (bw, bh).into()),
                    p.counter,
                    [0.0, 0.0, 0.0, 1.0],
                    Kind::Unspecified,
                )));
            }
        }
    }
    out
}

/// Windows and layer surfaces as the space draws them on `output`.
pub fn space_elements(renderer: &mut GlesRenderer, space: &Space<Window>, output: &Output) -> Vec<ScreenElement> {
    match smithay::desktop::space::space_render_elements(renderer, [space], output, 1.0) {
        Ok(es) => es.into_iter().map(ScreenElement::Space).collect(),
        Err(_) => Vec::new(),
    }
}

/// A screen's elements above the wallpaper, front first. Normally: pip and the borders over the
/// windows and layers. With the overview open on it (rwl's): its grid replaces the windows, their
/// borders and pip — the bar stays over it, the bottom and background layers under it.
#[allow(clippy::too_many_arguments)]
pub fn screen_body<'a>(
    renderer: &mut GlesRenderer,
    space: &Space<Window>,
    windows: &std::collections::HashMap<i64, Window>,
    pip: Option<&Pip>,
    overview: Option<&Overview>,
    cfg: &Input,
    output: &Output,
    size: Size<i32, Logical>,
    round: Option<Round<'a>>,
    fx: &Fx,
    borders: impl FnOnce(&mut GlesRenderer, Option<Round<'a>>) -> Vec<ScreenElement>,
) -> Vec<ScreenElement> {
    if overview.is_some_and(|o| &o.output == output) {
        let mut elems = layers(renderer, output, &[Layer::Overlay, Layer::Top]);
        elems.extend(extras(renderer, windows, None, overview, cfg, output, size, round));
        elems.extend(layers(renderer, output, &[Layer::Bottom, Layer::Background]));
        return elems;
    }
    let mut elems = extras(renderer, windows, pip, overview, cfg, output, size, round);
    elems.extend(borders(renderer, round));
    elems.extend(windows_and_layers(renderer, space, windows, output, round, fx));
    elems
}

/// The windows and layer surfaces on `output`, front first: with rounded corners or an effect
/// under way (rwl's fades and slides, `effects.rs`), each window drawn on its own — its popups
/// over it, square, at its alpha and offset; with rounded corners clipped to its rounded geometry
/// (a window covering the whole screen, fullscreen, stays square) — then the windows sliding out
/// of a view left, between the layers above the windows (overlay, top: the bar) and those below
/// (bottom, background); else as the space draws them.
pub fn windows_and_layers(
    renderer: &mut GlesRenderer,
    space: &Space<Window>,
    windows: &std::collections::HashMap<i64, Window>,
    output: &Output,
    round: Option<Round<'_>>,
    fx: &Fx,
) -> Vec<ScreenElement> {
    let corner = round.and_then(|r| r.corner().map(|p| (p.clone(), r.radius)));
    if corner.is_none() && !fx.active() {
        return space_elements(renderer, space, output);
    }
    let Some(out) = space.output_geometry(output) else { return Vec::new() };
    let id_of = |w: &Window| windows.iter().find(|(_, x)| *x == w).map(|(i, _)| *i);
    let mut elems = Vec::new();
    elems.extend(layers(renderer, output, &[Layer::Overlay, Layer::Top]));
    // the fading windows' damage markers: their alpha is not damage the renderer sees
    for (id, eid, counter) in fx.fading() {
        let Some(w) = windows.get(&id) else { continue };
        let Some(geo) = space.element_geometry(w) else { continue };
        if geo.overlaps(out) && geo.size.w > 0 && geo.size.h > 0 {
            let rect = Rectangle::new((geo.loc - out.loc).to_physical(1), geo.size.to_physical(1));
            elems.push(ScreenElement::Solid(SolidColorRenderElement::new(eid, rect, counter, [0.0; 4], Kind::Unspecified)));
        }
    }
    let shown: Vec<(Window, Point<i32, Logical>, f32, i32)> = space
        .elements()
        .rev()
        .filter_map(|w| {
            let loc = space.element_location(w)?;
            let (alpha, dx) = id_of(w).map_or((1.0, 0), |i| fx.of(i));
            Some((w.clone(), loc, alpha, dx))
        })
        .chain(fx.ghosts.iter().map(|g| (g.window.clone(), g.loc, fx.of(g.id).0, g.dx)))
        .collect();
    for (w, loc, alpha, dx) in shown {
        let geo = Rectangle::new(loc, w.geometry().size);
        let moved = Rectangle::new(loc + Point::from((dx, 0)), geo.size);
        if !moved.overlaps(out) || alpha <= 0.0 {
            continue;
        }
        let Some(surface) = w.wl_surface().map(|s| s.into_owned()) else { continue };
        let rel = moved.loc - out.loc;
        let render_loc: Point<i32, Physical> = (rel - w.geometry().loc).to_physical(1);
        for (popup, offset) in PopupManager::popups_for_surface(&surface) {
            let at = render_loc + (w.geometry().loc + offset - popup.geometry().loc).to_physical(1);
            elems.extend(
                render_elements_from_surface_tree::<_, WaylandSurfaceRenderElement<GlesRenderer>>(
                    renderer, popup.wl_surface(), at, 1.0, alpha, Kind::Unspecified,
                )
                .into_iter()
                .map(ScreenElement::Surface),
            );
        }
        let surfaces: Vec<WaylandSurfaceRenderElement<GlesRenderer>> =
            render_elements_from_surface_tree(renderer, &surface, render_loc, 1.0, alpha, Kind::Unspecified);
        let Some((program, radius)) = corner.as_ref().filter(|_| geo.size != out.size) else {
            elems.extend(surfaces.into_iter().map(ScreenElement::Surface));
            continue;
        };
        // the size asked of a tiled window (its committed one can lag during a resize, and the
        // clip would cut the window short), else the one it has
        let size = crate::frame_size(&w);
        elems.extend(surfaces.into_iter().map(|inner| {
            ScreenElement::Rounded(RoundedElem {
                inner,
                corner_x: rel.x as f32,
                corner_y: rel.y as f32,
                corner_w: size.w as f32,
                corner_h: size.h as f32,
                corner_r: *radius as f32,
                program: program.clone(),
            })
        }));
    }
    elems.extend(layers(renderer, output, &[Layer::Bottom, Layer::Background]));
    elems
}

/// The layer surfaces of `kinds` on `output`, front first.
fn layers(renderer: &mut GlesRenderer, output: &Output, kinds: &[Layer]) -> Vec<ScreenElement> {
    let map = layer_map_for_output(output);
    let mut out = Vec::new();
    for kind in kinds {
        for l in map.layers_on(*kind).rev() {
            let Some(geo) = map.layer_geometry(l) else { continue };
            out.extend(
                render_elements_from_surface_tree::<_, WaylandSurfaceRenderElement<GlesRenderer>>(
                    renderer,
                    l.wl_surface(),
                    geo.loc.to_physical(1),
                    1.0,
                    1.0,
                    Kind::Unspecified,
                )
                .into_iter()
                .map(ScreenElement::Surface),
            );
        }
    }
    out
}

/// How a frame's elements — laid out in the screen's logical space, at scale 1 — reach its
/// pixels: scaled by the screen's `scale` (rwl's monitor_rules; a client told the scale draws a
/// buffer that large, sampled as is) and by rwl's startup `zoom` about the screen's centre, as
/// one rescale (the origin and factor); none when there is nothing to scale.
pub fn rescale(zoom: Option<f64>, scale: f64, size: Size<i32, Logical>) -> Option<(Point<i32, Physical>, f64)> {
    let k = zoom.unwrap_or(1.0) * scale;
    if zoom.is_none() && (scale - 1.0).abs() < 1e-9 {
        return None;
    }
    if zoom.is_none() || (1.0 - k).abs() < 1e-6 {
        return Some((Point::from((0, 0)), k));
    }
    // the centre C lands where the scale alone puts it: o + k (C - o) = scale C
    let f = (scale - k) / (1.0 - k);
    let (cx, cy) = (f64::from(size.w) / 2.0, f64::from(size.h) / 2.0);
    Some((Point::from(((cx * f).round() as i32, (cy * f).round() as i32)), k))
}

#[cfg(test)]
mod tests {
    use super::*;

    /// A point `p` through a rescale (as `RescaleRenderElement` moves an element's corner).
    fn through(r: (Point<i32, Physical>, f64), p: (f64, f64)) -> (f64, f64) {
        let (o, k) = r;
        (f64::from(o.x) + k * (p.0 - f64::from(o.x)), f64::from(o.y) + k * (p.1 - f64::from(o.y)))
    }

    #[test]
    fn scale_and_zoom() {
        let size = Size::from((1000, 500));
        assert!(rescale(None, 1.0, size).is_none());
        // a screen at 2: everything doubled from the corner
        let r = rescale(None, 2.0, size).unwrap();
        assert_eq!(through(r, (100.0, 50.0)), (200.0, 100.0));
        // the zoom alone: about the centre
        let r = rescale(Some(1.2), 1.0, size).unwrap();
        assert_eq!(through(r, (500.0, 250.0)), (500.0, 250.0));
        // both: the centre where the scale puts it, the rest zoomed about it
        let r = rescale(Some(1.2), 1.5, size).unwrap();
        let c = through(r, (500.0, 250.0));
        assert!((c.0 - 750.0).abs() < 1.0 && (c.1 - 375.0).abs() < 1.0, "{c:?}");
    }
}
