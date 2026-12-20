-- ╭──────────────────────────────────────────────────────────────────────────╮
-- │   I N P U T   ·   l o c a l   o v e r r i d e                            │
-- ╰──────────────────────────────────────────────────────────────────────────╯

-- Russian next to US, Alt + Shift to switch (the Windows default).
--
-- The shell's settings (state/quickshell/settings.json → "keyboard") hold the
-- same values and are pushed at login and after every reload, so this file is
-- the fallback: emptying the store in the settings window must not drop the
-- second layout. Nothing else here; modules/input.lua keeps the rest.

hl.config({
    input = {
        kb_layout  = "us,ru",
        kb_options = "grp:alt_shift_toggle",
    },
})

-- Cursor feel: the air-drag tilt from hypr-dynamic-cursors. modules/input.lua
-- leaves the mode at "none" so only shake-to-find is on; tilt keeps the
-- pointer leaning into the direction it is thrown. The shake block from the
-- module stays in place (this only overrides the mode and tilt table).
if hl.plugin.dynamic_cursors ~= nil then
    hl.config({
        plugin = {
            dynamic_cursors = {
                mode = "tilt",
                tilt = {
                    limit      = 5000,
                    activation = "negative_quadratic",
                    window     = 100,
                    full       = 35,
                },
            },
        },
    })
end
