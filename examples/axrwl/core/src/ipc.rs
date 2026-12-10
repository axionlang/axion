//! rwl's command socket and `rwl msg` (`features/integration/ipc/`, `ipc.rs`).
//!
//! The server binds `$XDG_RUNTIME_DIR/axrwl-<wayland socket>.sock` (one per running axrwl: a
//! nested or test instance never takes the session's) and exports its path as `RWL_SOCK` and
//! `AXRWL_SOCK` to the programs it starts, so rwl's own `rwl msg` reaches it too. One text
//! command per connection; `status`, `clients` and `info` answer before closing, `subscribe` and
//! `watch` keep the connection and stream. What the window manager decides (views, tags, the
//! layout, focus, …) goes to it as event 19 (a command code, its argument, the monitor id or −1
//! for the selected one); what the core does itself (spawn, chvt, the wallpaper, the queries) is
//! done here. The queries read what the window manager reports every round: each monitor's status
//! (`axrwl_bar_status`, the bar's lines) and each window's state (`axrwl_client_state`).
//!
//! The client side, `axrwl msg …` (`run`), is rwl's: WM commands to that socket (`AXRWL_SOCK`,
//! else `RWL_SOCK`), bar commands (`-title`, `-status`, …) to the bar's sockets in
//! `$XDG_RUNTIME_DIR/dwlb`.

use std::collections::{BTreeMap, HashMap};
use std::io::{BufRead as _, Read, Write};
use std::os::unix::fs::PermissionsExt as _;
use std::os::unix::net::{UnixListener, UnixStream};
use std::path::{Path, PathBuf};

use smithay::reexports::calloop::{Interest, LoopHandle, Mode, PostAction, generic::Generic};

use crate::Core;

/// What the window manager last said of a window.
#[derive(Clone, Copy, Default, PartialEq, Eq)]
pub struct Client {
    pub mon: i64,
    pub tags: i64,
    pub floating: bool,
    pub fullscreen: bool,
    pub urgent: bool,
}

/// What the window manager last said of a monitor: its status lines (rwl's), viewed and
/// occupied tags, layout symbol.
#[derive(Clone, Default, PartialEq, Eq)]
pub struct Mon {
    pub text: String,
    /// the selected monitor
    pub selected: bool,
    pub viewed: i64,
    pub occupied: i64,
    pub layout: String,
}

#[derive(Default)]
pub struct Server {
    pub path: Option<PathBuf>,
    /// `subscribe` connections and their output filter
    subscribers: Vec<(UnixStream, Option<String>)>,
    /// `watch` connections and the event kinds they want (`None`: all)
    watchers: Vec<(UnixStream, Option<Vec<String>>)>,
    pub clients: BTreeMap<i64, Client>,
    pub mons: BTreeMap<i64, Mon>,
    /// as last streamed: the status, each window's state and title, the focus, each monitor's
    /// tags and layout, the screens
    sent_status: String,
    seen_clients: BTreeMap<i64, Client>,
    /// each window's app id and title as last seen (a closed window's are gone with it)
    titles: HashMap<i64, (String, String)>,
    focus: i64,
    seen_mons: BTreeMap<i64, Mon>,
    screens: Vec<String>,
    /// the config's wallpaper while one set by `wallpaper <path>` is shown
    saved_wallpaper: Option<crate::wallpaper::Settings>,
}

fn runtime_dir() -> Option<PathBuf> {
    std::env::var_os("XDG_RUNTIME_DIR").filter(|d| !d.is_empty()).map(PathBuf::from)
}

/// Binds the socket and exports its path (rwl's `register`): only in the user's private
/// `XDG_RUNTIME_DIR` (`spawn` runs anything as this user), and only for this user (0600).
pub fn register(handle: &LoopHandle<'static, Core>, core: &mut Core) {
    let Some(dir) = runtime_dir() else {
        eprintln!("axrwl: XDG_RUNTIME_DIR is unset: no command socket (axrwl msg)");
        return;
    };
    let path = dir.join(format!("axrwl-{}.sock", core.socket.to_string_lossy()));
    let _ = std::fs::remove_file(&path);
    let listener = match UnixListener::bind(&path) {
        Ok(l) => l,
        Err(e) => {
            eprintln!("axrwl: command socket {}: {e}", path.display());
            return;
        }
    };
    if std::fs::set_permissions(&path, std::fs::Permissions::from_mode(0o600)).is_err() {
        let _ = std::fs::remove_file(&path);
        return;
    }
    let _ = listener.set_nonblocking(true);
    let source = handle.insert_source(Generic::new(listener, Interest::READ, Mode::Level), |_, l, core| {
        while let Ok((stream, _)) = l.accept() {
            handle_connection(stream, core);
        }
        Ok(PostAction::Continue)
    });
    if source.is_err() {
        let _ = std::fs::remove_file(&path);
        return;
    }
    // SAFETY: as WAYLAND_DISPLAY in `axrwl_init`: set before any thread of ours reads the
    // environment, for the programs started from here
    unsafe {
        std::env::set_var("RWL_SOCK", &path);
        std::env::set_var("AXRWL_SOCK", &path);
    }
    core.ipc.path = Some(path);
}

/// The socket removed as the compositor quits.
pub fn unregister(core: &mut Core) {
    if let Some(p) = core.ipc.path.take() {
        let _ = std::fs::remove_file(p);
    }
}

/// One connection: its command read (bounded in time and size: a stalled client must not freeze
/// the session), then answered, kept for streaming, or handed on.
fn handle_connection(mut stream: UnixStream, core: &mut Core) {
    let _ = stream.set_nonblocking(false);
    let _ = stream.set_read_timeout(Some(std::time::Duration::from_millis(200)));
    let _ = stream.set_write_timeout(Some(std::time::Duration::from_millis(200)));
    let mut buf = String::new();
    if Read::by_ref(&mut stream).take(64 * 1024).read_to_string(&mut buf).is_err() {
        return;
    }
    let words: Vec<&str> = buf.split_whitespace().collect();
    let Some((&cmd, args)) = words.split_first() else { return };
    match cmd {
        "subscribe" => {
            let filter = args.first().map(|s| (*s).to_owned());
            let _ = stream.write_all(filtered(&status_text(core), filter.as_deref()).as_bytes());
            let _ = stream.set_nonblocking(true);
            core.ipc.subscribers.push((stream, filter));
        }
        "watch" => {
            let kinds: Vec<String> = args
                .iter()
                .flat_map(|a| a.split(','))
                .filter(|s| !s.is_empty())
                .map(str::to_owned)
                .collect();
            let _ = stream.set_nonblocking(true);
            core.ipc.watchers.push((stream, (!kinds.is_empty()).then_some(kinds)));
        }
        "status" => {
            let _ = stream.write_all(filtered(&status_text(core), args.first().copied()).as_bytes());
        }
        "clients" => {
            let focused = core.wm_focus_id;
            let objs: Vec<String> = core.ipc.clients.keys().map(|id| window_obj(core, *id, focused)).collect();
            let _ = stream.write_all(format!("[{}]\n", objs.join(",")).as_bytes());
        }
        "info" => {
            let id = core.wm_focus_id;
            let Some(c) = core.ipc.clients.get(&id).copied() else { return };
            let (app, title) = core.windows.get(&id).map(crate::app_and_title).unwrap_or_default();
            let (fs, fl) = (u32::from(c.fullscreen), u32::from(c.floating));
            let out = match args.first().copied() {
                None => format!("title: {title}\nclass: {app}\ntags: {}\nfullscreen: {fs}\nfloating: {fl}\n", c.tags),
                Some("title") => format!("{title}\n"),
                Some("class" | "appid") => format!("{app}\n"),
                Some("tags") => format!("{}\n", c.tags),
                Some("fullscreen") => format!("{fs}\n"),
                Some("floating") => format!("{fl}\n"),
                Some(_) => return,
            };
            let _ = stream.write_all(out.as_bytes());
        }
        _ => command(cmd, args, core),
    }
}

/// The window manager's commands, as event 19 (code, argument, monitor or −1), and those the core
/// does itself.
fn command(cmd: &str, args: &[&str], core: &mut Core) {
    let int = |i: usize| args.get(i).and_then(|s| s.parse::<i64>().ok());
    let wm = |core: &mut Core, code: i64, arg: i64, mon: i64| core.push(19, [code, arg, mon, 0]);
    match cmd {
        // per output: `<cmd> [output] <value>` — output a name, `selected` or `all`
        "view" | "toggleview" | "setlayout" => {
            let (out, val) = match args {
                [o, v, ..] => (*o, *v),
                [v] => ("selected", *v),
                [] => return,
            };
            let Ok(v) = val.parse::<i64>() else { return };
            let code = match cmd {
                "view" => 1,
                "toggleview" => 2,
                _ => 3,
            };
            let mons: Vec<i64> = match out {
                "selected" => vec![-1],
                "all" => core.ipc.mons.keys().copied().collect(),
                name => core.output_ids.get(name).copied().into_iter().collect(),
            };
            for m in mons {
                wm(core, code, v, m);
            }
        }
        "tag" | "toggletag" | "focusstack" | "incnmaster" | "viewnextocctag" | "focusmon" | "tagmon"
        | "viewtag_spawn" => {
            let Some(v) = int(0) else { return };
            let code = match cmd {
                "tag" => 4,
                "toggletag" => 5,
                "focusstack" => 6,
                "incnmaster" => 7,
                "viewnextocctag" => 9,
                "focusmon" => 10,
                "tagmon" => 11,
                _ => 12,
            };
            wm(core, code, v, -1);
        }
        // rwl's step is a fraction (0.05); the window manager's mfact is in percent
        "setmfact" => {
            if let Some(d) = args.first().and_then(|s| s.parse::<f64>().ok()) {
                wm(core, 8, (d * 100.0).round() as i64, -1);
            }
        }
        "cyclelayout" => wm(core, 13, 0, -1),
        "zoom" => wm(core, 14, 0, -1),
        "viewprev" => wm(core, 15, 0, -1),
        "killclient" => wm(core, 16, 0, -1),
        "togglefloating" => wm(core, 17, 0, -1),
        "togglefullscreen" => wm(core, 18, 0, -1),
        "togglepassthrough" => wm(core, 19, 0, -1),
        "reloadconfig" => wm(core, 20, 0, -1),
        "focusurgent" => wm(core, 22, 0, -1),
        "togglebar" => wm(core, 23, 0, -1),
        "barprompt" => wm(core, 24, 0, -1),
        "togglegaps" => wm(core, 25, 0, -1),
        "quit" => wm(core, 21, 0, -1),
        "chvt" => {
            if let Some(n) = int(0) {
                crate::udev::change_vt(core, n as i32);
            }
        }
        "spawn" if !args.is_empty() => {
            crate::spawn(core, &args.join(" "));
        }
        // rwl's: a wallpaper over the config's, on every tag (`off`: the config's again)
        "wallpaper" => match args.first().copied() {
            Some("off" | "none" | "clear") => set_wallpaper(core, None, None),
            Some(path) => set_wallpaper(core, Some(path), args.get(1).copied()),
            None => {}
        },
        // rwl's native screen locker
        "lock" => crate::lock::lock(core),
        // (OpenBSD's apm resume in rwl; here the core notices a resume itself, but the gamma
        // ramps are put back on asking too)
        "resume" => crate::udev::resumed(core),
        _ => eprintln!("axrwl: msg: unknown or not ported: {cmd}"),
    }
}

/// rwl's wallpaper override: `path` on every tag (in `mode`, else the config's), over the
/// config's; none: the config's again.
pub fn set_wallpaper(core: &mut Core, path: Option<&str>, mode: Option<&str>) {
    match path {
        None => {
            if let Some(w) = core.ipc.saved_wallpaper.take() {
                core.input_cfg.wallpaper = w;
            }
        }
        Some(path) => {
            if core.ipc.saved_wallpaper.is_none() {
                core.ipc.saved_wallpaper = Some(core.input_cfg.wallpaper.clone());
            }
            let mode = mode.map_or(core.input_cfg.wallpaper.mode, crate::wallpaper::Mode::parse);
            core.input_cfg.wallpaper = crate::wallpaper::Settings { tags: Vec::new(), default: Some(path.to_owned()), mode };
            crate::wallpaper::preload(core);
        }
    }
}

/// Every monitor's status lines, left to right (rwl's `format_status`).
fn status_text(core: &Core) -> String {
    let mut mons: Vec<(i64, &Mon)> = core.ipc.mons.iter().map(|(id, m)| (*id, m)).collect();
    mons.sort_by_key(|(id, _)| core.reported.get(id).map_or(0, |a| a[1]));
    mons.iter().map(|(_, m)| m.text.as_str()).collect()
}

fn filtered(text: &str, output: Option<&str>) -> String {
    match output {
        None => text.to_owned(),
        Some(name) => text.lines().filter(|l| l.starts_with(name)).flat_map(|l| [l, "\n"]).collect(),
    }
}

/// A string inside JSON quotes.
fn esc(s: &str) -> String {
    let mut out = String::with_capacity(s.len());
    for c in s.chars() {
        match c {
            '"' => out.push_str("\\\""),
            '\\' => out.push_str("\\\\"),
            '\n' => out.push_str("\\n"),
            '\r' => out.push_str("\\r"),
            '\t' => out.push_str("\\t"),
            c if (c as u32) < 0x20 => out.push_str(&format!("\\u{:04x}", c as u32)),
            c => out.push(c),
        }
    }
    out
}

/// A monitor's index, left to right (rwl numbers its monitors so).
pub(crate) fn mon_index(core: &Core, mon: i64) -> usize {
    let mut ids: Vec<(i64, i64)> = core.reported.iter().map(|(id, a)| (a[1], *id)).collect();
    ids.sort_unstable();
    ids.iter().position(|(_, id)| *id == mon).unwrap_or(0)
}

/// rwl's JSON object of a window.
fn window_obj(core: &Core, id: i64, focused: i64) -> String {
    let c = core.ipc.clients.get(&id).copied().unwrap_or_default();
    let w = core.windows.get(&id);
    let (app, title) = w
        .map(crate::app_and_title)
        .filter(|(a, t)| !a.is_empty() || !t.is_empty())
        .or_else(|| core.ipc.titles.get(&id).cloned())
        .unwrap_or_default();
    let geo = w
        .and_then(|w| core.space.element_geometry(w))
        .filter(|g| g.loc.x > -50_000)
        .map_or((0, 0, 0, 0), |g| (g.loc.x, g.loc.y, g.size.w, g.size.h));
    format!(
        "{{\"app_id\":\"{}\",\"title\":\"{}\",\"tags\":{},\"monitor\":{},\"floating\":{},\"fullscreen\":{},\"focused\":{},\"x\":{},\"y\":{},\"w\":{},\"h\":{}}}",
        esc(&app),
        esc(&title),
        c.tags,
        mon_index(core, c.mon),
        c.floating,
        c.fullscreen,
        id == focused,
        geo.0,
        geo.1,
        geo.2,
        geo.3,
    )
}

/// rwl's layout names, from the window manager's symbols.
pub(crate) fn layout_name(core: &Core, symbol: &str) -> String {
    // (the config's layouts by their symbols, else the built-in symbols)
    if let Some((_, kind)) = core.input_cfg.layouts.iter().find(|(s, _)| s == symbol) {
        return kind.clone();
    }
    match symbol {
        "[]=" => "tile",
        "[M]" => "monocle",
        "||" => "col",
        ">>>" => "scroll",
        "[@]" => "dwindle",
        "(B)" => "bstack",
        "|-|" => "centeredmaster",
        _ => "",
    }
    .to_owned()
}

/// A line to every `watch` connection that wants `kind`; those gone are dropped.
fn fan_out(watchers: &mut Vec<(UnixStream, Option<Vec<String>>)>, kind: &str, line: &str) {
    let line = format!("{line}\n");
    watchers.retain_mut(|(s, kinds)| {
        if kinds.as_ref().is_some_and(|k| !k.iter().any(|k| k == kind)) {
            return true;
        }
        s.write_all(line.as_bytes()).is_ok()
    });
}

/// Window `id` is going: `watch` is told (before it is forgotten, its last state with it).
pub fn window_closed(core: &mut Core, id: i64) {
    if core.ipc.seen_clients.contains_key(&id) && !core.ipc.watchers.is_empty() {
        let obj = window_obj(core, id, core.wm_focus_id);
        fan_out(&mut core.ipc.watchers, "window", &format!("{{\"event\":\"window\",\"action\":\"close\",\"window\":{obj}}}"));
    }
    core.ipc.clients.remove(&id);
    core.ipc.seen_clients.remove(&id);
    core.ipc.titles.remove(&id);
}

/// After a round of events: what changed since the last is streamed — the status to `subscribe`
/// connections (rwl prints it on every change), rwl's JSON events to `watch` ones.
pub fn settle(core: &mut Core) {
    if !core.ipc.subscribers.is_empty() {
        let text = status_text(core);
        if text != core.ipc.sent_status {
            core.ipc.subscribers.retain_mut(|(s, filter)| {
                let out = filtered(&text, filter.as_deref());
                out.is_empty() || s.write_all(out.as_bytes()).is_ok()
            });
            core.ipc.sent_status = text;
        }
    }
    if core.ipc.watchers.is_empty() {
        // (kept current, so a watch started later reports only what changes from then)
        core.ipc.seen_clients.clone_from(&core.ipc.clients);
        core.ipc.seen_mons.clone_from(&core.ipc.mons);
        core.ipc.focus = core.wm_focus_id;
        core.ipc.screens = screens(core);
        let titles: Vec<(i64, (String, String))> =
            core.ipc.clients.keys().map(|id| (*id, core.windows.get(id).map(crate::app_and_title).unwrap_or_default())).collect();
        core.ipc.titles = titles.into_iter().collect();
        return;
    }
    let mut lines: Vec<(&'static str, String)> = Vec::new();
    let focused = core.wm_focus_id;
    // screens come and go
    let now = screens(core);
    for name in now.iter().filter(|n| !core.ipc.screens.contains(n)) {
        lines.push(("monitor", format!("{{\"event\":\"monitor\",\"action\":\"add\",\"name\":\"{}\"}}", esc(name))));
    }
    for name in core.ipc.screens.iter().filter(|n| !now.contains(n)) {
        lines.push(("monitor", format!("{{\"event\":\"monitor\",\"action\":\"remove\",\"name\":\"{}\"}}", esc(name))));
    }
    core.ipc.screens = now;
    // windows: opened, retitled, fullscreen changed, urgent
    let ids: Vec<i64> = core.ipc.clients.keys().copied().collect();
    for id in ids {
        let c = core.ipc.clients[&id];
        let names = core.windows.get(&id).map(crate::app_and_title).unwrap_or_default();
        let obj = window_obj(core, id, focused);
        match core.ipc.seen_clients.get(&id).copied() {
            None => lines.push(("window", format!("{{\"event\":\"window\",\"action\":\"open\",\"window\":{obj}}}"))),
            Some(old) => {
                if core.ipc.titles.get(&id).is_some_and(|t| t.1 != names.1) {
                    lines.push(("title", format!("{{\"event\":\"title\",\"window\":{obj}}}")));
                }
                if old.fullscreen != c.fullscreen {
                    lines.push(("fullscreen", format!("{{\"event\":\"fullscreen\",\"window\":{obj}}}")));
                }
                if c.urgent && !old.urgent {
                    lines.push(("urgency", format!("{{\"event\":\"urgency\",\"window\":{obj}}}")));
                }
            }
        }
        core.ipc.titles.insert(id, names);
    }
    core.ipc.seen_clients.clone_from(&core.ipc.clients);
    if focused != core.ipc.focus {
        let line = if core.ipc.clients.contains_key(&focused) {
            format!("{{\"event\":\"focus\",\"window\":{}}}", window_obj(core, focused, focused))
        } else {
            "{\"event\":\"focus\",\"window\":null}".to_owned()
        };
        lines.push(("focus", line));
        core.ipc.focus = focused;
    }
    // monitors: the view, the windows on them, the layout
    let mons: Vec<(i64, Mon)> = core.ipc.mons.iter().map(|(id, m)| (*id, m.clone())).collect();
    for (id, m) in &mons {
        let old = core.ipc.seen_mons.get(id).cloned();
        let i = mon_index(core, *id);
        if old.as_ref().is_none_or(|o| o.viewed != m.viewed || o.occupied != m.occupied) {
            lines.push(("tag", format!("{{\"event\":\"tag\",\"monitor\":{i},\"selected\":{},\"occupied\":{}}}", m.viewed, m.occupied)));
        }
        if let Some(o) = old.filter(|o| o.layout != m.layout) {
            lines.push((
                "layout",
                format!("{{\"event\":\"layout\",\"monitor\":{i},\"old\":\"{}\",\"new\":\"{}\"}}", layout_name(core, &o.layout), layout_name(core, &m.layout)),
            ));
        }
    }
    core.ipc.seen_mons = mons.into_iter().collect();
    for (kind, line) in lines {
        fan_out(&mut core.ipc.watchers, kind, &line);
    }
}

fn screens(core: &Core) -> Vec<String> {
    let mut v: Vec<String> = core.space.outputs().map(smithay::output::Output::name).collect();
    v.sort();
    v
}

// ─── the client: `axrwl msg …` ─────────────────────────────────────────────────────────────────

fn wm_socket() -> Option<UnixStream> {
    let path = std::env::var("AXRWL_SOCK").or_else(|_| std::env::var("RWL_SOCK")).ok()?;
    UnixStream::connect(path).ok()
}

fn not_running() -> i64 {
    eprintln!("axrwl msg: AXRWL_SOCK / RWL_SOCK not set or compositor not running");
    1
}

/// A command sent; with `answer`, the reply printed; with `stream`, every line pushed printed
/// as it comes, until the compositor closes the connection.
fn wm_send(cmd: &str, answer: bool, stream: bool) -> i64 {
    let Some(mut s) = wm_socket() else { return not_running() };
    let _ = s.write_all(cmd.as_bytes());
    let _ = s.shutdown(std::net::Shutdown::Write);
    if stream {
        let stdout = std::io::stdout();
        for line in std::io::BufReader::new(s).lines() {
            let Ok(l) = line else { break };
            let mut out = stdout.lock();
            if writeln!(out, "{l}").is_err() || out.flush().is_err() {
                break;
            }
        }
    } else if answer {
        let mut buf = String::new();
        let _ = s.read_to_string(&mut buf);
        print!("{buf}");
        let _ = std::io::stdout().flush();
    }
    0
}

fn usage() -> i64 {
    eprintln!(
        "Usage: axrwl msg <wm-command> [args…]
       axrwl msg status [<output>]
       axrwl msg subscribe [<output>]
       axrwl msg clients                         (JSON window list)
       axrwl msg watch [window,focus,tag,title,layout,fullscreen,monitor,urgency]
       axrwl msg view [<output>] <tagmask>
       axrwl msg toggleview [<output>] <tagmask>
       axrwl msg setlayout [<output>] <index>
       axrwl msg tag|toggletag <tagmask>
       axrwl msg focusstack|focusmon|tagmon|viewnextocctag <1|-1>
       axrwl msg incnmaster <delta>
       axrwl msg setmfact <delta>
       axrwl msg cyclelayout|zoom|viewprev|killclient|togglefloating|togglefullscreen
       axrwl msg togglepassthrough|reloadconfig|focusurgent|quit
       axrwl msg spawn <cmd> [args…]
       axrwl msg chvt <n>
       axrwl msg viewtag_spawn <tagmask>
       axrwl msg info [title|class|appid|tags|fullscreen|floating]
       axrwl msg togglebar|barprompt|togglegaps
       axrwl msg lock
       axrwl msg wallpaper <path> [fill|fit|stretch|center] | wallpaper off
       axrwl msg -prompt <output>
       axrwl msg -status <output> <text>
       axrwl msg -title <output> [<secs>] [<#rrggbb>] <text>
       axrwl msg -show|-hide|-toggle-visibility <output>
       axrwl msg -set-top|-set-bottom|-toggle-location <output>"
    );
    1
}

/// `axrwl msg ARGS…` (rwl's `ipc::run`); the exit status.
pub fn run(args: &[String]) -> i64 {
    let Some(cmd) = args.first() else { return usage() };
    if cmd.starts_with('-') {
        return run_bar(args);
    }
    let line = args.join(" ");
    let has = |n: usize| args.len() > n;
    match cmd.as_str() {
        "status" | "info" | "clients" => wm_send(&line, true, false),
        "subscribe" | "watch" => wm_send(&line, false, true),
        "view" | "toggleview" | "setlayout" if has(1) => wm_send(&line, false, false),
        "tag" | "toggletag" | "focusstack" | "focusmon" | "tagmon" | "viewnextocctag" | "incnmaster" | "setmfact" | "chvt"
        | "viewtag_spawn" | "spawn" | "wallpaper"
            if has(1) =>
        {
            wm_send(&line, false, false)
        }
        "cyclelayout" | "zoom" | "viewprev" | "killclient" | "togglefloating" | "togglefullscreen" | "togglepassthrough"
        | "reloadconfig" | "focusurgent" | "resume" | "quit" | "togglebar" | "barprompt" | "togglegaps" | "lock" => {
            wm_send(cmd, false, false)
        }
        _ => {
            eprintln!("axrwl msg: unknown or incomplete command: {cmd}");
            usage()
        }
    }
}

/// A command to every bar's socket (rwl's `bar_send`): `<output> <cmd> [data]`.
fn bar_send(dir: &Path, output: &str, cmd: &str, data: Option<&str>) {
    let msg = data.map_or_else(|| format!("{output} {cmd}"), |d| format!("{output} {cmd} {d}"));
    let Ok(entries) = std::fs::read_dir(dir) else { return };
    entries
        .flatten()
        .filter(|e| e.file_name().to_string_lossy().starts_with("dwlb-"))
        .filter_map(|e| UnixStream::connect(e.path()).ok())
        .for_each(|mut s| {
            let _ = s.write_all(msg.as_bytes());
        });
}

fn run_bar(args: &[String]) -> i64 {
    let Some(dir) = runtime_dir().map(|d| d.join("dwlb")) else {
        eprintln!("axrwl msg: XDG_RUNTIME_DIR not set; cannot locate bar sockets");
        return 1;
    };
    let mut i = 0;
    while i < args.len() {
        let arg = args[i].as_str();
        let (has1, has2) = (i + 1 < args.len(), i + 2 < args.len());
        let simple = |c: &str| bar_send(&dir, &args[i + 1], c, None);
        match arg {
            "-prompt" if has1 => {
                simple("prompt");
                i += 2;
            }
            "-status" if has2 => {
                bar_send(&dir, &args[i + 1], "status", Some(&args[i + 2]));
                i += 3;
            }
            "-title" if has2 => {
                let output = &args[i + 1];
                let mut j = i + 2;
                let mut payload = String::new();
                // an optional duration (digits), then an optional #rrggbb colour
                if j < args.len() && !args[j].is_empty() && args[j].chars().all(|c| c.is_ascii_digit()) {
                    payload.push_str(&args[j]);
                    payload.push(' ');
                    j += 1;
                }
                if j < args.len() && args[j].starts_with('#') {
                    payload.push_str(&args[j]);
                    payload.push(' ');
                    j += 1;
                }
                if j >= args.len() {
                    eprintln!("axrwl msg: -title requires a text argument");
                    return 1;
                }
                payload.push_str(&args[j]);
                bar_send(&dir, output, "title", Some(&payload));
                i = j + 1;
            }
            "-show" | "-hide" | "-toggle-visibility" | "-set-top" | "-set-bottom" | "-toggle-location" if has1 => {
                simple(&arg[1..]);
                i += 2;
            }
            other => {
                eprintln!("axrwl msg: unknown or incomplete bar command: {other}");
                return usage();
            }
        }
    }
    0
}
