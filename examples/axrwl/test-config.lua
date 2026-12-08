-- A config in rwl's format (~/.config/rwl/config.lua) for scripts/axrwl-test.sh: every setting
-- axrwl reads differs from its built-in one, so the test sees each read. Not a setup to copy.
local M, C = "M", "C"
local function tag(i) return 1 << (i - 1) end

tags = { number = 4 }

windows = {
    border_px    = 3,
    gaps_px      = 6,
    smart_gaps   = true,
    follow       = false,
    border_color = 0x11223344,
    focus_color  = 0xff0000ff,
}

monitor_rules = { mfact = 0.6, nmaster = 1, layout = 0 }

cursor = { mouse_focus = false }

-- the first is the one in use at start (monitor_rules.layout = 0)
layouts = {
    { symbol = "(B)", kind = "bstack"  },
    { symbol = "[]=", kind = "tile"    },
    { symbol = "[M]", kind = "monocle" },
}

rules = {
    { id = "foot",            tags = tag(3), switch_to_tag = true },
    { title = "no-such-title", floating = true },
}

-- the test presses them by their place in the table: key=1 … key=5 (an action axrwl does not
-- have is left out of the numbering, as it is left unbound)
keys = {
    { mods = M,     key = "t",   action = "set_layout", index = 1 },        -- 1
    { mods = M,     key = "Tab", action = "cycle_layout" },                 -- 2
    { mods = M..C,  key = "+",   action = "set_mfact", delta = 0.05 },      -- 3
    { mods = M,     key = "p",   action = "toggle_pip" },                   -- (not ported)
    { mods = M,     key = "g",   action = "toggle_gaps" },                  -- 4
    { mods = M,     key = "1",   action = "view_tag_spawn", mask = tag(1) }, -- 5
}

buttons = { { mods = M, button = "left", action = "move" } }

auto_spawn = { [1] = "true" }
