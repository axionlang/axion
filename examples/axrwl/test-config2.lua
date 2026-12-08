-- A second config for scripts/axrwl-test.sh: per-tag layouts, a scratchpad, per-app keys and
-- passthrough. The terminals (foot) go to tag 2; the extra window (AXRWL_TEST_EXTRA, app id
-- "scratchterm") is the scratchpad, floating, on tag 2 too. Not a setup to copy.
local M = "M"
local scratch = { "foot", "-a", "scratchterm" }

windows = { border_px = 0 }

layouts = {
    { symbol = "[]=", kind = "tile"    },
    { symbol = "[M]", kind = "monocle" },
    { symbol = "(B)", kind = "bstack"  },
}

-- tag 2 by its number of tiled windows: one monocle, two tile, more bstack
pertag_layouts = { [2] = { "monocle", "tile", "bstack" } }

rules = {
    { id = "foot",        tags = 1 << 1, switch_to_tag = true },
    { id = "scratchterm", tags = 1 << 1, floating = true, scratch_key = "s" },
}

-- pressed by the test as press=64*100000+KEYSYM
keys = {
    { mods = M, key = "s", action = "toggle_scratch", scratch_key = "s", cmd = scratch },
    { mods = M, key = "h", action = "focus_or_toggle_scratch", scratch_key = "s", cmd = scratch },
    { mods = M, key = "t", action = "set_layout", index = 0 },
    { mods = M, key = "r", action = "reset_layout" },
    { mods = M, key = "x", action = "toggle_passthrough" },
    -- the same key: monocle while the scratchpad is focused, bstack anywhere else
    { mods = M, key = "y", action = "set_layout", index = 1, app_id = "scratchterm" },
    { mods = M, key = "y", action = "set_layout", index = 2 },
}
