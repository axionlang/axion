-- A config in rwl's format for scripts/axrwl-test.sh: rwl's Lua hooks — a "lua" layout (rows
-- half the width, from on_arrange), on_window_rule floating the third window, on_window_open
-- sending the second to tag 2 (as a rule: it never shows on tag 1), a `call` key (Mod+g)
-- switching to tile and moving the focused window to tag 3. Not a setup to copy.
layouts = {
    { symbol = "[G]", kind = "lua" },
    { symbol = "[]=", kind = "tile" },
}

function on_arrange(n, area, symbol)
    local cells = {}
    local h = area.h // n
    for i = 1, n do
        cells[i] = { x = area.x, y = area.y + (i - 1) * h, w = area.w // 2, h = h }
    end
    return cells
end

local seen = 0
function on_window_rule(win)
    seen = seen + 1
    if seen == 3 then
        return { floating = true }
    end
end

local opened = 0
function on_window_open(win)
    opened = opened + 1
    if opened == 2 then
        win:set_tags(rwl.tag(2))
    end
end

function go()
    rwl.set_layout("tile")
    local f = rwl.focused()
    if f then f:set_tags(rwl.tag(3)) end
end

keys = {
    { mods = "M", key = "g", action = "call", fn = "go" },
}
