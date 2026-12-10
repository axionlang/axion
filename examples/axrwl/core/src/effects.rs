//! rwl's effects (`features/effects/`): windows fading in as they first show and out as they
//! are closed (`fade_in_ms`, `fade_out_ms`), the windows of the view left sliding out and those
//! of the new one sliding in as the view changes (`tag_transition`, `tag_transition_ms`), and the
//! whole screen zooming into place once, at startup (`startup_zoom_ms`, `startup_zoom_amount`,
//! `startup_zoom_direction`). `effects.enable = false` turns every one off.
//!
//! The window manager places and hides windows; the core infers what slides from what it is told
//! between a view change (`axrwl_tag_switch`) and the end of that round of events: a window shown
//! on that screen and hidden slides out — drawn from here, as it is already out of the space (no
//! input reaches it) — and one hidden and placed there slides in. Nothing here changes where a
//! window is: only where and how opaque it is drawn.

use std::collections::{HashMap, HashSet};
use std::time::Instant;

use smithay::backend::renderer::element::Id;
use smithay::backend::renderer::utils::CommitCounter;
use smithay::desktop::Window;
use smithay::utils::{Logical, Point, Rectangle};

/// rwl's `effects` table (its defaults: no fades, 100 ms slides, a 2 s zoom in from 80%).
#[derive(Clone, Debug)]
pub struct Settings {
    pub fade_in_ms: u32,
    pub fade_out_ms: u32,
    pub tag_transition: bool,
    pub tag_transition_ms: u32,
    pub startup_zoom_ms: u32,
    pub startup_zoom_amount: f64,
    /// `startup_zoom_direction = "out"`: from larger than the screen, shrinking into place
    pub zoom_out: bool,
}

impl Default for Settings {
    fn default() -> Self {
        Settings {
            fade_in_ms: 0,
            fade_out_ms: 0,
            tag_transition: true,
            tag_transition_ms: 100,
            startup_zoom_ms: 2000,
            startup_zoom_amount: 0.2,
            zoom_out: false,
        }
    }
}

impl Settings {
    fn slides(&self) -> bool {
        self.tag_transition && self.tag_transition_ms > 0
    }
}

/// A slide: from `from` to `to` pixels to the side of the window's place.
#[derive(Clone, Copy)]
struct Slide {
    start: Instant,
    from: f64,
    to: f64,
}

/// A window of the view left, sliding out: drawn at `loc` (where it was) plus the slide.
pub struct Ghost {
    pub id: i64,
    pub window: Window,
    pub loc: Point<i32, Logical>,
    slide: Slide,
    pub dx: i32,
}

/// A view change on a screen, while the window manager lays it out anew.
struct Pending {
    screen: Rectangle<i32, Logical>,
    out_to: f64,
    in_from: f64,
    start: Instant,
}

#[derive(Default)]
pub struct Fx {
    /// windows fading: since when, and whether out (a window asked to close)
    fades: HashMap<i64, (Instant, bool)>,
    /// windows announced but not shown yet (their fade in starts with their first buffer)
    to_fade_in: HashSet<i64>,
    slides: HashMap<i64, Slide>,
    pub ghosts: Vec<Ghost>,
    pending: Option<Pending>,
    /// each animated window's current alpha and offset, as of the last `advance`
    now: HashMap<i64, (f32, i32)>,
    /// per window: an element id and counter bumped each frame it fades (its alpha is not part
    /// of the damage the renderer tracks)
    damage: HashMap<i64, (Id, CommitCounter)>,
    zoom_start: Option<Instant>,
    zoom_done: bool,
}

/// Cubic ease-out (rwl's): fast at first, settling softly.
fn ease(t: f64) -> f64 {
    1.0 - (1.0 - t).powi(3)
}

impl Fx {
    /// A window announced to the window manager: it fades in once it shows (with `fade_in_ms`).
    pub fn opened(&mut self, cfg: &Settings, id: i64) {
        if cfg.fade_in_ms > 0 {
            self.to_fade_in.insert(id);
        }
    }

    /// The window manager asked window `id` to close: it fades out meanwhile (with
    /// `fade_out_ms`); still there once faded, it declined (a "save changes?") and shows again.
    pub fn closing(&mut self, cfg: &Settings, id: i64) {
        if cfg.fade_out_ms > 0 && !self.fades.get(&id).is_some_and(|f| f.1) {
            self.fades.insert(id, (Instant::now(), true));
        }
    }

    pub fn gone(&mut self, id: i64) {
        self.fades.remove(&id);
        self.to_fade_in.remove(&id);
        self.slides.remove(&id);
        self.ghosts.retain(|g| g.id != id);
        self.now.remove(&id);
        self.damage.remove(&id);
    }

    /// The view of the screen at `screen` changes from tags `old` to `new`: rwl's direction — a
    /// higher tag is to the right, so the old windows leave to the left and the new come from the
    /// right (and the other way round).
    pub fn tag_switch(&mut self, cfg: &Settings, screen: Rectangle<i32, Logical>, old: i64, new: i64) {
        if !cfg.slides() || old == 0 || new == 0 || old == new {
            return;
        }
        let w = f64::from(screen.size.w);
        let right = new.trailing_zeros() >= old.trailing_zeros();
        self.pending = Some(Pending {
            screen,
            out_to: if right { -w } else { w },
            in_from: if right { w } else { -w },
            start: Instant::now(),
        });
    }

    /// Window `id`, at `loc` on a screen (`x` > −50 000: not hidden), is being hidden: during a
    /// view change on its screen, it slides out.
    pub fn hiding(&mut self, id: i64, window: &Window, loc: Option<Point<i32, Logical>>) {
        let Some(p) = &self.pending else { return };
        let Some(loc) = loc.filter(|l| l.x > -50_000) else { return };
        if !p.screen.contains(loc) || self.ghosts.iter().any(|g| g.id == id) {
            return;
        }
        self.slides.remove(&id);
        self.ghosts.push(Ghost {
            id,
            window: window.clone(),
            loc,
            slide: Slide { start: p.start, from: 0.0, to: p.out_to },
            dx: 0,
        });
    }

    /// Window `id`, at `was` before (hidden: `x` ≤ −50 000; none: never placed), is placed at
    /// `rect`: during a view change on that screen, a hidden one that has shown before slides in,
    /// and so does a new one (a rule's switch_to_tag: it comes with its view — nothing is drawn
    /// of it before its first buffer, so no empty box slides).
    pub fn placing(&mut self, id: i64, was: Option<Point<i32, Logical>>, rect: Rectangle<i32, Logical>, shown_before: bool) {
        self.ghosts.retain(|g| g.id != id);
        let Some(p) = &self.pending else { return };
        let back = shown_before && was.is_some_and(|l| l.x <= -50_000);
        if !(back || was.is_none()) || !p.screen.overlaps(rect) {
            return;
        }
        self.slides.insert(id, Slide { start: p.start, from: p.in_from, to: 0.0 });
    }

    /// The round of events is over: the view change, if any, is laid out. (Slides long over are
    /// dropped here too: with nothing drawn — headless — no frame would.)
    pub fn settled(&mut self) {
        self.pending = None;
        let old = |s: &Slide| s.start.elapsed().as_secs() >= 5;
        self.slides.retain(|_, s| !old(s));
        self.ghosts.retain(|g| !old(&g.slide));
    }

    /// One frame: every animation moved on (`shown(id)`: window `id` has its first buffer — rwl
    /// fades a window in from then, shown or not).
    /// Whether anything still moves.
    pub fn advance(&mut self, cfg: &Settings, shown: impl Fn(i64) -> bool) -> bool {
        let now = Instant::now();
        let ms = |since: Instant| now.saturating_duration_since(since).as_secs_f64() * 1000.0;
        let starting: Vec<i64> = self.to_fade_in.iter().copied().filter(|id| shown(*id)).collect();
        for id in starting {
            self.to_fade_in.remove(&id);
            self.fades.insert(id, (now, false));
        }
        self.now.clear();
        let (fin, fout) = (f64::from(cfg.fade_in_ms), f64::from(cfg.fade_out_ms));
        self.fades.retain(|_, (start, out)| {
            let d = if *out { fout } else { fin };
            d > 0.0 && ms(*start) < d
        });
        for (id, (start, out)) in &self.fades {
            let d = if *out { fout } else { fin };
            let t = (ms(*start) / d).clamp(0.0, 1.0) as f32;
            self.now.insert(*id, (if *out { 1.0 - t } else { t }, 0));
        }
        let dur = f64::from(cfg.tag_transition_ms.max(1));
        let at = |s: &Slide| {
            let t = (ms(s.start) / dur).min(1.0);
            ((s.to - s.from).mul_add(ease(t), s.from).round() as i32, t >= 1.0)
        };
        self.slides.retain(|_, s| !at(s).1);
        for (id, s) in &self.slides {
            let e = self.now.entry(*id).or_insert((1.0, 0));
            e.1 = at(s).0;
        }
        self.ghosts.retain(|g| !at(&g.slide).1);
        for g in &mut self.ghosts {
            g.dx = at(&g.slide).0;
        }
        for id in self.fades.keys() {
            let d = self.damage.entry(*id).or_insert_with(|| (Id::new(), CommitCounter::default()));
            d.1.increment();
        }
        !self.fades.is_empty() || !self.slides.is_empty() || !self.ghosts.is_empty() || !self.to_fade_in.is_empty()
    }

    /// Window `id`'s alpha and horizontal offset this frame.
    pub fn of(&self, id: i64) -> (f32, i32) {
        self.now.get(&id).copied().unwrap_or((1.0, 0))
    }

    /// Whether any window is drawn otherwise than the space would (each is then drawn on its own).
    pub fn active(&self) -> bool {
        !self.now.is_empty() || !self.ghosts.is_empty() || !self.to_fade_in.is_empty()
    }

    /// The fading windows' damage markers: (id, element id, counter).
    pub fn fading(&self) -> Vec<(i64, Id, CommitCounter)> {
        self.fades.keys().filter_map(|id| self.damage.get(id).map(|(e, c)| (*id, e.clone(), *c))).collect()
    }

    /// The startup zoom's scale this frame (`None`: over, or off). Its clock starts with the
    /// first frame drawn, so the whole of it shows however long the start took.
    pub fn zoom(&mut self, cfg: &Settings) -> Option<f64> {
        if self.zoom_done {
            return None;
        }
        if cfg.startup_zoom_ms == 0 {
            self.zoom_done = true;
            return None;
        }
        let start = *self.zoom_start.get_or_insert_with(Instant::now);
        let t = start.elapsed().as_secs_f64() * 1000.0 / f64::from(cfg.startup_zoom_ms);
        if t >= 1.0 {
            self.zoom_done = true;
            return None;
        }
        let from = if cfg.zoom_out { 1.0 + cfg.startup_zoom_amount } else { 1.0 - cfg.startup_zoom_amount };
        Some((1.0 - from).mul_add(ease(t), from))
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    fn screen() -> Rectangle<i32, Logical> {
        Rectangle::new((0, 0).into(), (1000, 500).into())
    }

    /// rwl's direction: to a higher tag the new windows come from the right (+width) toward 0.
    #[test]
    fn slide_in_from_the_right_settles_at_zero() {
        let cfg = Settings { tag_transition_ms: 50, ..Settings::default() };
        let mut fx = Fx::default();
        fx.tag_switch(&cfg, screen(), 1, 4);
        fx.placing(7, Some((-100_000, -100_000).into()), Rectangle::new((10, 10).into(), (100, 100).into()), true);
        fx.settled();
        assert!(fx.advance(&cfg, |_| true));
        let (alpha, dx) = fx.of(7);
        assert!((alpha - 1.0).abs() < f32::EPSILON);
        assert!(dx > 0 && dx <= 1000, "dx {dx}");
        std::thread::sleep(std::time::Duration::from_millis(60));
        assert!(!fx.advance(&cfg, |_| true));
        assert_eq!(fx.of(7), (1.0, 0));
    }

    /// Back to a lower tag: from the left. A window shown before (not hidden) does not slide, nor
    /// one never shown, nor any without a view change, nor with tag_transition off.
    #[test]
    fn slide_rules() {
        let cfg = Settings::default();
        let hidden = Some((-100_000, -100_000).into());
        let rect = Rectangle::new((10, 10).into(), (100, 100).into());
        let mut fx = Fx::default();
        fx.tag_switch(&cfg, screen(), 4, 1);
        fx.placing(1, hidden, rect, true);
        fx.placing(2, Some((10, 10).into()), rect, true);
        fx.placing(3, hidden, rect, false);
        // a new window (never placed: a rule's switch_to_tag) comes with its view
        fx.placing(6, None, rect, false);
        fx.advance(&cfg, |_| true);
        assert!(fx.of(1).1 < 0);
        assert_eq!(fx.of(2).1, 0);
        assert_eq!(fx.of(3).1, 0);
        assert_eq!(fx.of(6).1, fx.of(1).1);
        fx.settled();
        fx.placing(4, hidden, rect, true);
        let off = Settings { tag_transition: false, ..Settings::default() };
        fx.tag_switch(&off, screen(), 1, 2);
        fx.placing(5, hidden, rect, true);
        fx.advance(&cfg, |_| true);
        assert_eq!(fx.of(4).1, 0);
        assert_eq!(fx.of(5).1, 0);
    }

    /// A fade in starts with the window's first buffer, and a fade out a window survives ends
    /// with it opaque again.
    #[test]
    fn fades() {
        let cfg = Settings { fade_in_ms: 40, fade_out_ms: 40, ..Settings::default() };
        let mut fx = Fx::default();
        fx.opened(&cfg, 1);
        assert!(fx.advance(&cfg, |_| false));
        assert_eq!(fx.of(1), (1.0, 0));
        fx.advance(&cfg, |_| true);
        assert!(fx.of(1).0 < 0.5);
        fx.closing(&cfg, 2);
        fx.advance(&cfg, |_| true);
        assert!(fx.of(2).0 > 0.5);
        std::thread::sleep(std::time::Duration::from_millis(50));
        assert!(!fx.advance(&cfg, |_| true));
        assert_eq!(fx.of(1), (1.0, 0));
        assert_eq!(fx.of(2), (1.0, 0));
        // none configured: nothing fades
        let mut quiet = Fx::default();
        quiet.opened(&Settings::default(), 3);
        quiet.closing(&Settings::default(), 3);
        assert!(!quiet.advance(&Settings::default(), |_| true));
    }

    /// The startup zoom: from 1 − amount ("in") or 1 + amount ("out") toward 1, then off.
    #[test]
    fn startup_zoom() {
        let cfg = Settings { startup_zoom_ms: 40, startup_zoom_amount: 0.2, ..Settings::default() };
        let mut fx = Fx::default();
        let z = fx.zoom(&cfg).unwrap_or(0.0);
        assert!((0.79..0.9).contains(&z), "{z}");
        std::thread::sleep(std::time::Duration::from_millis(50));
        assert_eq!(fx.zoom(&cfg), None);
        assert_eq!(fx.zoom(&cfg), None);
        let mut out = Fx::default();
        let z = out.zoom(&Settings { zoom_out: true, ..cfg.clone() }).unwrap_or(0.0);
        assert!((1.1..1.21).contains(&z), "{z}");
        assert_eq!(Fx::default().zoom(&Settings { startup_zoom_ms: 0, ..cfg }), None);
    }
}
