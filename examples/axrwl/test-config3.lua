-- A config in rwl's format for scripts/axrwl-test.sh: rwl's mod-tap — `key = ""`, run by tapping
-- Mod alone (M) or by holding Mod while tapping Shift (M..S). Not a setup to copy.
local M, S = "M", "S"

keys = {
    { mods = M,    key = "", action = "toggle_overview_all" },
    { mods = M..S, key = "", action = "toggle_overview" },
}
