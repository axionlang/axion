-- A config in rwl's format for scripts/axrwl-test.sh: rwl's per-monitor `monitor_rules` on two
-- headless screens — the second named, first in the space at scale 2, monocle, wider master; the
-- first by the unnamed rule, right of it. Not a setup to copy.
monitor_rules = {
    { name = "headless-2", mfact = 0.7, layout = 1, scale = 2, x = 0, y = 0 },
    { mfact = 0.6, nmaster = 1, layout = 0 },
}
