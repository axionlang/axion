//! rwl's Lua hooks (its `hooks` feature, src/features/integration/hooks.rs): the config's Lua
//! state is kept after it runs, and the functions it defines are called on the compositor's
//! events —
//!
//! ```lua
//! function on_window_rule(win)  -- before the window manager places a new window; returns
//!                               -- overrides { tags, floating, monitor, switch_to_tag,
//!                               -- scratch_key, no_swallow } or nil
//! function on_window_open(win)  function on_window_close(win)  function on_focus(win)
//! function on_title_change(win, title)  function on_fullscreen(win, on)  function on_urgency(win)
//! function on_tag_switch(old, new)  function on_layout_change(old, new)
//! function on_monitor_add(name)  function on_monitor_remove(name)  function on_monitor_layout()
//! function on_startup()  function on_lock()  function on_unlock()  function on_config_error(msg)
//! function on_arrange(n, area, symbol)  -- the "lua" layout kind: n {x,y,w,h} cells
//! ```
//!
//! — and a `call` key runs a function of the config by name. A window is a handle with
//! `win:app_id() title() tags() is_floating() is_fullscreen() monitor() geometry() pid()
//! parent()` and `win:set_tags(m) toggle_tag(m) set_floating(b) set_fullscreen(b) focus() close()
//! move_to_monitor(dir) warp() set_scratch(key)`; the `rwl` table has `rwl.tag(n) count(mask)
//! clients() focused() sel_tags() layout() monitors() workarea() pointer()` to read and
//! `rwl.spawn view toggle_view set_layout reset_layout zoom inc_nmaster set_mfact focus_monitor
//! reload set_wallpaper preload notify` to act.
//!
//! As rwl: the readers answer from a snapshot of the state taken as the hook fires (the window
//! manager's last report: `axrwl_client_state`, `axrwl_bar_status`), and the actions are queued,
//! then done once the hook returns — the core's own here, the window manager's sent to it as
//! events (19 its commands, 20 a window's: code, window, argument).

use std::cell::{Cell, RefCell};
use std::collections::BTreeMap;

use mlua::{Lua, UserData, UserDataMethods, Value, Variadic};
use smithay::reexports::wayland_server::Resource as _;
use smithay::wayland::seat::WaylandFocus;

use crate::Core;

/// A window as a hook sees it.
#[derive(Clone, Default)]
struct Win {
    app: String,
    title: String,
    tags: i64,
    floating: bool,
    fullscreen: bool,
    /// the monitor's index, left to right (rwl's)
    monitor: i64,
    geometry: Option<(i32, i32, i32, i32)>,
    pid: Option<i32>,
    parent: Option<i64>,
    /// closed (`on_window_close`: still read, no longer counted)
    gone: bool,
}

#[derive(Default)]
struct Snapshot {
    wins: BTreeMap<i64, Win>,
    /// the selected monitor's index, and the focused window (0 none)
    sel: i64,
    focused: i64,
    sel_tags: i64,
    layout: Option<String>,
    monitors: usize,
    workarea: (i64, i64, i64, i64),
    pointer: Option<(f64, f64)>,
}

/// What a hook asked for, done after it returns.
enum Cmd {
    Spawn(String),
    /// a command of the window manager's (event 19: code, argument, the selected monitor)
    Wm(i64, i64),
    /// one on a window (event 20: code, window, argument)
    Win(i64, i64, i64),
    Close(i64),
    Wallpaper(Option<String>, Option<String>),
    Preload(String),
}

thread_local! {
    static LUA: RefCell<Option<Lua>> = const { RefCell::new(None) };
    static QUEUE: RefCell<Vec<Cmd>> = const { RefCell::new(Vec::new()) };
    static SNAP: RefCell<Option<Snapshot>> = const { RefCell::new(None) };
    static STARTED: Cell<bool> = const { Cell::new(false) };
}

/// What the hooks saw last, to fire on what changed.
#[derive(Default)]
pub struct Seen {
    clients: BTreeMap<i64, crate::ipc::Client>,
    titles: BTreeMap<i64, String>,
    focus: i64,
    mons: BTreeMap<i64, (i64, String)>,
    screens: Vec<String>,
    /// a rule's overrides for a window the window manager has not placed yet
    pub rules: BTreeMap<i64, Rule>,
}

/// `on_window_rule`'s answer (each field: none, the rule's value stands).
#[derive(Default, Clone)]
pub struct Rule {
    pub tags: Option<i64>,
    pub floating: Option<bool>,
    pub monitor: Option<i64>,
    pub switch_to_tag: Option<bool>,
    pub scratch_key: Option<char>,
}

fn enqueue(c: Cmd) {
    QUEUE.with(|q| q.borrow_mut().push(c));
}

/// The window manager's command codes (`msgAct` in axrwl.axi).
const VIEW: i64 = 1;
const TOGGLE_VIEW: i64 = 2;
const SET_LAYOUT: i64 = 3;
const INC_NMASTER: i64 = 7;
const SET_MFACT: i64 = 8;
const FOCUS_MON: i64 = 10;
const ZOOM: i64 = 14;
const RELOAD: i64 = 20;
const RESET_LAYOUT: i64 = 26;

fn layout_index(name: &str) -> Option<i64> {
    LAYOUTS.with(|l| l.borrow().iter().position(|(_, k)| k.eq_ignore_ascii_case(name)).map(|i| i as i64))
}

thread_local! {
    /// the config's layouts in order: (symbol, kind)
    static LAYOUTS: RefCell<Vec<(String, String)>> = const { RefCell::new(Vec::new()) };
}

fn with_snap<R>(f: impl FnOnce(&Snapshot) -> R) -> Option<R> {
    SNAP.with(|s| s.borrow().as_ref().map(f))
}

fn win_field<R>(id: i64, f: impl FnOnce(&Win) -> R) -> Option<R> {
    with_snap(|s| s.wins.get(&id).map(f)).flatten()
}

/// A window handle (its id).
#[derive(Clone, Copy)]
struct LuaWin(i64);

impl UserData for LuaWin {
    fn add_methods<M: UserDataMethods<Self>>(m: &mut M) {
        m.add_method("id", |_, this, ()| Ok(this.0));
        m.add_method("app_id", |_, this, ()| Ok(win_field(this.0, |w| w.app.clone())));
        m.add_method("title", |_, this, ()| Ok(win_field(this.0, |w| w.title.clone())));
        m.add_method("tags", |_, this, ()| Ok(win_field(this.0, |w| w.tags).unwrap_or(0)));
        m.add_method("is_floating", |_, this, ()| Ok(win_field(this.0, |w| w.floating).unwrap_or(false)));
        m.add_method("is_fullscreen", |_, this, ()| Ok(win_field(this.0, |w| w.fullscreen).unwrap_or(false)));
        m.add_method("monitor", |_, this, ()| Ok(win_field(this.0, |w| w.monitor)));
        m.add_method("geometry", |lua, this, ()| match win_field(this.0, |w| w.geometry).flatten() {
            Some((x, y, w, h)) => Ok(Value::Table(rect(lua, x.into(), y.into(), w.into(), h.into())?)),
            None => Ok(Value::Nil),
        });
        m.add_method("pid", |_, this, ()| Ok(win_field(this.0, |w| w.pid).flatten()));
        m.add_method("parent", |_, this, ()| Ok(win_field(this.0, |w| w.parent).flatten().map(LuaWin)));
        m.add_method("set_tags", |_, this, mask: i64| {
            enqueue(Cmd::Win(1, this.0, mask));
            Ok(())
        });
        m.add_method("set_floating", |_, this, on: bool| {
            enqueue(Cmd::Win(2, this.0, i64::from(on)));
            Ok(())
        });
        m.add_method("focus", |_, this, ()| {
            enqueue(Cmd::Win(3, this.0, 0));
            Ok(())
        });
        m.add_method("set_fullscreen", |_, this, on: bool| {
            enqueue(Cmd::Win(4, this.0, i64::from(on)));
            Ok(())
        });
        m.add_method("toggle_tag", |_, this, mask: i64| {
            enqueue(Cmd::Win(5, this.0, mask));
            Ok(())
        });
        m.add_method("move_to_monitor", |_, this, dir: i64| {
            enqueue(Cmd::Win(6, this.0, dir));
            Ok(())
        });
        m.add_method("warp", |_, this, ()| {
            enqueue(Cmd::Win(7, this.0, 0));
            Ok(())
        });
        m.add_method("set_scratch", |_, this, key: String| {
            enqueue(Cmd::Win(8, this.0, key.chars().next().map_or(0, |c| i64::from(u32::from(c)))));
            Ok(())
        });
        m.add_method("close", |_, this, ()| {
            enqueue(Cmd::Close(this.0));
            Ok(())
        });
    }
}

fn rect(lua: &Lua, x: i64, y: i64, w: i64, h: i64) -> mlua::Result<mlua::Table> {
    let t = lua.create_table()?;
    t.set("x", x)?;
    t.set("y", y)?;
    t.set("w", w)?;
    t.set("h", h)?;
    Ok(t)
}

/// The `rwl` table, set before the config runs (its functions may name it).
pub fn setup(lua: &Lua) -> mlua::Result<()> {
    let rwl = lua.create_table()?;
    let f = |name: &str, func: mlua::Function| rwl.set(name, func);
    f("spawn", lua.create_function(|_, argv: Variadic<String>| {
        let words: Vec<String> = argv.into_iter().collect();
        // (one argument: a shell command line; several: an argv)
        let cmd = if words.len() == 1 { words[0].clone() } else { words.iter().map(|w| crate::config::quote(w)).collect::<Vec<_>>().join(" ") };
        if !cmd.is_empty() {
            enqueue(Cmd::Spawn(cmd));
        }
        Ok(())
    })?)?;
    f("view", lua.create_function(|_, mask: i64| {
        enqueue(Cmd::Wm(VIEW, mask));
        Ok(())
    })?)?;
    f("toggle_view", lua.create_function(|_, mask: i64| {
        enqueue(Cmd::Wm(TOGGLE_VIEW, mask));
        Ok(())
    })?)?;
    f("notify", lua.create_function(|_, msg: String| {
        eprintln!("axrwl: [hook] {msg}");
        Ok(())
    })?)?;
    f("tag", lua.create_function(|_, n: i64| Ok(if (1..=31).contains(&n) { 1i64 << (n - 1) } else { 0 }))?)?;
    f("count", lua.create_function(|_, mask: Option<i64>| {
        let mask = mask.filter(|m| *m != 0).unwrap_or(-1);
        Ok(with_snap(|s| s.wins.values().filter(|w| !w.gone && w.monitor == s.sel && w.tags & mask != 0).count() as i64)
            .unwrap_or(0))
    })?)?;
    f("set_layout", lua.create_function(|_, v: Value| {
        let idx = match v {
            Value::Integer(i) => Some(i),
            Value::String(s) => layout_index(&s.to_string_lossy()),
            _ => None,
        };
        if let Some(i) = idx.filter(|i| *i >= 0) {
            enqueue(Cmd::Wm(SET_LAYOUT, i));
        }
        Ok(())
    })?)?;
    f("reset_layout", lua.create_function(|_, ()| {
        enqueue(Cmd::Wm(RESET_LAYOUT, 0));
        Ok(())
    })?)?;
    f("zoom", lua.create_function(|_, ()| {
        enqueue(Cmd::Wm(ZOOM, 0));
        Ok(())
    })?)?;
    f("inc_nmaster", lua.create_function(|_, d: i64| {
        enqueue(Cmd::Wm(INC_NMASTER, d));
        Ok(())
    })?)?;
    // (rwl's step is a fraction; the window manager's mfact is in percent)
    f("set_mfact", lua.create_function(|_, d: f64| {
        enqueue(Cmd::Wm(SET_MFACT, (d * 100.0).round() as i64));
        Ok(())
    })?)?;
    f("focus_monitor", lua.create_function(|_, d: i64| {
        enqueue(Cmd::Wm(FOCUS_MON, d));
        Ok(())
    })?)?;
    f("reload", lua.create_function(|_, ()| {
        enqueue(Cmd::Wm(RELOAD, 0));
        Ok(())
    })?)?;
    f("focused", lua.create_function(|_, ()| Ok(with_snap(|s| s.focused).filter(|f| *f != 0).map(LuaWin)))?)?;
    f("clients", lua.create_function(|lua, ()| {
        let ids = with_snap(|s| {
            s.wins.iter().filter(|(_, w)| !w.gone && w.monitor == s.sel && w.tags & s.sel_tags != 0).map(|(id, _)| *id).collect::<Vec<_>>()
        })
        .unwrap_or_default();
        let t = lua.create_table()?;
        for (i, id) in ids.into_iter().enumerate() {
            t.set(i + 1, LuaWin(id))?;
        }
        Ok(t)
    })?)?;
    f("sel_tags", lua.create_function(|_, ()| Ok(with_snap(|s| s.sel_tags).unwrap_or(0)))?)?;
    f("layout", lua.create_function(|_, ()| Ok(with_snap(|s| s.layout.clone()).flatten()))?)?;
    f("monitors", lua.create_function(|_, ()| Ok(with_snap(|s| s.monitors as i64).unwrap_or(0)))?)?;
    f("workarea", lua.create_function(|lua, ()| {
        let (x, y, w, h) = with_snap(|s| s.workarea).unwrap_or_default();
        rect(lua, x, y, w, h)
    })?)?;
    f("pointer", lua.create_function(|lua, ()| match with_snap(|s| s.pointer).flatten() {
        Some((x, y)) => {
            let t = lua.create_table()?;
            t.set("x", x)?;
            t.set("y", y)?;
            Ok(Value::Table(t))
        }
        None => Ok(Value::Nil),
    })?)?;
    f("set_wallpaper", lua.create_function(|_, (path, mode): (Option<String>, Option<String>)| {
        enqueue(Cmd::Wallpaper(path.filter(|p| !p.is_empty()), mode));
        Ok(())
    })?)?;
    f("preload", lua.create_function(|_, path: String| {
        if !path.is_empty() {
            enqueue(Cmd::Preload(path));
        }
        Ok(())
    })?)?;
    lua.globals().set("rwl", rwl)
}

/// The Lua state of the config just run kept for the hooks (the one before dropped), and the
/// config's layouts (symbol, kind) for `rwl.set_layout` by name.
pub fn install(lua: Lua, layouts: Vec<(String, String)>) {
    LUA.with(|c| *c.borrow_mut() = Some(lua));
    LAYOUTS.with(|l| *l.borrow_mut() = layouts);
    QUEUE.with(|q| q.borrow_mut().clear());
}

fn has(name: &str) -> bool {
    LUA.with(|c| c.borrow().as_ref().is_some_and(|l| l.globals().get::<mlua::Function>(name).is_ok()))
}

/// The snapshot the readers answer from, taken now.
fn refresh(core: &Core) {
    let sel = core.ipc.mons.iter().find(|(_, m)| m.selected).map_or(0, |(id, _)| *id);
    let mut wins = BTreeMap::new();
    for (id, w) in &core.windows {
        let c = core.ipc.clients.get(id).copied().unwrap_or_default();
        let (app, title) = crate::app_and_title(w);
        let geometry = core
            .space
            .element_geometry(w)
            .filter(|g| g.loc.x > -50_000)
            .map(|g| (g.loc.x, g.loc.y, g.size.w, g.size.h));
        let pid = w
            .wl_surface()
            .and_then(|s| s.client())
            .and_then(|c| c.get_credentials(&core.dh).ok())
            .map(|c| c.pid);
        let parent = w.toplevel().and_then(smithay::wayland::shell::xdg::ToplevelSurface::parent).and_then(|p| {
            core.windows.iter().find(|(_, x)| x.wl_surface().is_some_and(|s| *s == p)).map(|(i, _)| *i)
        });
        let monitor = crate::ipc::mon_index(core, c.mon) as i64;
        wins.insert(*id, Win { app, title, tags: c.tags, floating: c.floating, fullscreen: c.fullscreen, monitor, geometry, pid, parent, gone: false });
    }
    let selm = core.ipc.mons.get(&sel);
    let area = core.reported.get(&sel).map_or((0, 0, 0, 0), |a| (a[1], a[2], a[3], a[4]));
    let snap = Snapshot {
        wins,
        sel: crate::ipc::mon_index(core, sel) as i64,
        focused: core.wm_focus_id,
        sel_tags: selm.map_or(0, |m| m.viewed),
        layout: selm.map(|m| crate::ipc::layout_name(core, &m.layout)),
        monitors: core.space.outputs().count(),
        workarea: area,
        pointer: core.seat.get_pointer().map(|p| {
            let l = p.current_location();
            (l.x, l.y)
        }),
    };
    SNAP.with(|s| *s.borrow_mut() = Some(snap));
}

/// Calls the config's `name` with `args` (a Lua error is printed, the compositor goes on), then
/// does what it asked.
fn fire<A: mlua::IntoLuaMulti>(core: &mut Core, name: &str, args: A) {
    if !has(name) {
        return;
    }
    refresh(core);
    LUA.with(|c| {
        let guard = c.borrow();
        let Some(lua) = guard.as_ref() else { return };
        if let Ok(func) = lua.globals().get::<mlua::Function>(name) {
            if let Err(e) = func.call::<()>(args) {
                eprintln!("axrwl: [hook] {name}: {e}");
            }
        }
    });
    drain(core);
}

/// The actions the hooks queued, done (a few passes: a hook's action may fire another).
pub fn drain(core: &mut Core) {
    for _ in 0..8 {
        let cmds = QUEUE.with(|q| std::mem::take(&mut *q.borrow_mut()));
        if cmds.is_empty() {
            return;
        }
        for c in cmds {
            match c {
                Cmd::Spawn(cmd) => {
                    crate::spawn(core, &cmd);
                }
                Cmd::Wm(code, arg) => core.push(19, [code, arg, -1, 0]),
                Cmd::Win(code, id, arg) => core.push(20, [code, id, arg, 0]),
                Cmd::Close(id) => {
                    crate::close_window(core, id);
                }
                Cmd::Wallpaper(path, mode) => crate::ipc::set_wallpaper(core, path.as_deref(), mode.as_deref()),
                Cmd::Preload(path) => crate::wallpaper::preload_path(core, &path),
            }
        }
    }
}

/// `on_window_rule(win)` for a new window, before the window manager is told of it; its
/// overrides kept for the window manager to read (`axrwl_rule_override`).
pub fn window_rule(core: &mut Core, id: i64) {
    if !has("on_window_rule") {
        return;
    }
    refresh(core);
    let rule = LUA.with(|c| {
        let guard = c.borrow();
        let lua = guard.as_ref()?;
        let func = lua.globals().get::<mlua::Function>("on_window_rule").ok()?;
        match func.call::<Value>(LuaWin(id)) {
            Ok(Value::Table(t)) => Some(Rule {
                tags: t.get::<Option<i64>>("tags").ok().flatten(),
                floating: t.get::<Option<bool>>("floating").ok().flatten(),
                monitor: t.get::<Option<i64>>("monitor").ok().flatten(),
                switch_to_tag: t.get::<Option<bool>>("switch_to_tag").ok().flatten(),
                scratch_key: t.get::<Option<String>>("scratch_key").ok().flatten().and_then(|s| s.chars().next()),
            }),
            Ok(_) => None,
            Err(e) => {
                eprintln!("axrwl: [hook] on_window_rule: {e}");
                None
            }
        }
    });
    if let Some(r) = rule {
        core.hooks.rules.insert(id, r);
    }
    drain(core);
}

/// The "lua" layout: `on_arrange(n, area, symbol)` for `n` tiled windows in `area` (x, y, w,
/// h; the monitor's mfact and nmaster with it) — `n` cells, each shrunk by the border (`bw`,
/// none for a lone window) as the built-in layouts; anything wrong (no function, an error, too
/// few cells) fills the area for every window, so none is lost.
pub fn arrange(n: i64, area: (i64, i64, i64, i64), mfact: f64, nmaster: i64, symbol: &str, bw: i64) -> Vec<(i64, i64, i64, i64)> {
    let (x0, y0, w0, h0) = area;
    let fallback = vec![(x0, y0, w0, h0); n.max(0) as usize];
    let cells = LUA.with(|c| -> Option<Vec<(i64, i64, i64, i64)>> {
        let guard = c.try_borrow().ok()?;
        let lua = guard.as_ref()?;
        let func = lua.globals().get::<mlua::Function>("on_arrange").ok()?;
        let a = rect(lua, x0, y0, w0, h0).ok()?;
        a.set("mfact", mfact).ok()?;
        a.set("nmaster", nmaster).ok()?;
        let t: mlua::Table = match func.call((n, a, symbol)) {
            Ok(t) => t,
            Err(e) => {
                eprintln!("axrwl: [hook] on_arrange: {e}");
                return None;
            }
        };
        let bw = if n > 1 { bw } else { 0 };
        let mut out = Vec::new();
        for i in 1..=n {
            let r: mlua::Table = t.get(i).ok()?;
            let g = |k: &str, d: i64| r.get::<f64>(k).map_or(d, |v| v.round() as i64);
            out.push((g("x", x0) + bw, g("y", y0) + bw, (g("w", w0) - 2 * bw).max(1), (g("h", h0) - 2 * bw).max(1)));
        }
        Some(out)
    });
    cells.unwrap_or(fallback)
}

/// A window the window manager just took in, its rules applied (`opened`; its state given here
/// before it reports the round's): `on_window_open` — what it asks is done in the same round,
/// before the window is laid out (a `win:set_tags` acts as a rule).
pub fn window_open(core: &mut Core, id: i64, c: crate::ipc::Client) {
    core.hooks.rules.remove(&id);
    core.hooks.clients.insert(id, c);
    if let Some(w) = core.windows.get(&id) {
        let title = crate::app_and_title(w).1;
        core.hooks.titles.insert(id, title);
    }
    fire(core, "on_window_open", LuaWin(id));
}

/// A `call` key: the config's function `name`.
pub fn call(core: &mut Core, name: &str) {
    fire(core, name, ());
}

pub fn lock(core: &mut Core) {
    fire(core, "on_lock", ());
}

pub fn unlock(core: &mut Core) {
    fire(core, "on_unlock", ());
}

pub fn config_error(core: &mut Core, msg: &str) {
    fire(core, "on_config_error", msg.to_owned());
}

/// A window's state as last read (kept as it closes, for `on_window_close`).
pub struct Last(Option<Win>);

pub fn last_state(core: &Core, id: i64) -> Last {
    if !has("on_window_close") {
        return Last(None);
    }
    refresh(core);
    Last(with_snap(|s| s.wins.get(&id).cloned()).flatten())
}

/// A window closed (gone from the core; the window manager told): `on_window_close` — its
/// handle reads its last state, `rwl.count` no longer counts it.
pub fn window_closed(core: &mut Core, id: i64, last: Last) {
    core.hooks.rules.remove(&id);
    core.hooks.clients.remove(&id);
    core.hooks.titles.remove(&id);
    let Some(mut win) = last.0 else { return };
    refresh(core);
    win.gone = true;
    SNAP.with(|s| {
        if let Some(s) = s.borrow_mut().as_mut() {
            s.wins.insert(id, win);
        }
    });
    LUA.with(|c| {
        let guard = c.borrow();
        let Some(lua) = guard.as_ref() else { return };
        if let Ok(func) = lua.globals().get::<mlua::Function>("on_window_close") {
            if let Err(e) = func.call::<()>(LuaWin(id)) {
                eprintln!("axrwl: [hook] on_window_close: {e}");
            }
        }
    });
    drain(core);
}

/// After each round the window manager reported: the hooks of what changed since the last one
/// — screens, windows opened, retitled, fullscreen, urgent, the focus, each monitor's view and
/// layout — and once, after the first screen, `on_startup` then `on_tag_switch(0, view)`.
pub fn settle(core: &mut Core) {
    let any = LUA.with(|c| c.borrow().is_some());
    if !any || core.ipc.mons.is_empty() {
        return;
    }
    // screens
    let mut now: Vec<String> = core.space.outputs().map(smithay::output::Output::name).collect();
    now.sort();
    let added: Vec<String> = now.iter().filter(|n| !core.hooks.screens.contains(n)).cloned().collect();
    let removed: Vec<String> = core.hooks.screens.iter().filter(|n| !now.contains(n)).cloned().collect();
    core.hooks.screens = now;
    if !STARTED.with(Cell::get) {
        STARTED.with(|s| s.set(true));
        fire(core, "on_startup", ());
        let view = core.ipc.mons.values().find(|m| m.selected).map_or(0, |m| m.viewed);
        fire(core, "on_tag_switch", (0i64, view));
    }
    for n in &added {
        fire(core, "on_monitor_add", n.clone());
    }
    for n in &removed {
        fire(core, "on_monitor_remove", n.clone());
    }
    if !added.is_empty() || !removed.is_empty() {
        fire(core, "on_monitor_layout", ());
    }
    // windows
    let ids: Vec<i64> = core.ipc.clients.keys().copied().collect();
    for id in ids {
        if !core.windows.contains_key(&id) {
            continue;
        }
        let c = core.ipc.clients[&id];
        let title = core.windows.get(&id).map(|w| crate::app_and_title(w).1).unwrap_or_default();
        match core.hooks.clients.get(&id).copied() {
            // (opened: fired as the window manager took it in, `window_open`)
            None => {}
            Some(old) => {
                if core.hooks.titles.get(&id).is_some_and(|t| *t != title) {
                    fire(core, "on_title_change", (LuaWin(id), title.clone()));
                }
                if old.fullscreen != c.fullscreen {
                    fire(core, "on_fullscreen", (LuaWin(id), c.fullscreen));
                }
                if c.urgent && !old.urgent {
                    fire(core, "on_urgency", LuaWin(id));
                }
            }
        }
        core.hooks.clients.insert(id, c);
        core.hooks.titles.insert(id, title);
    }
    let focused = core.wm_focus_id;
    if focused != core.hooks.focus {
        core.hooks.focus = focused;
        if focused != 0 && core.windows.contains_key(&focused) {
            fire(core, "on_focus", LuaWin(focused));
        }
    }
    // each monitor's view and layout
    let mons: Vec<(i64, i64, String)> = core.ipc.mons.iter().map(|(id, m)| (*id, m.viewed, m.layout.clone())).collect();
    for (id, viewed, layout) in mons {
        if let Some((old_view, old_layout)) = core.hooks.mons.get(&id).cloned() {
            if old_view != viewed {
                fire(core, "on_tag_switch", (old_view, viewed));
            }
            if old_layout != layout {
                let (o, n) = (crate::ipc::layout_name(core, &old_layout), crate::ipc::layout_name(core, &layout));
                fire(core, "on_layout_change", (o, n));
            }
        }
        core.hooks.mons.insert(id, (viewed, layout));
    }
}
