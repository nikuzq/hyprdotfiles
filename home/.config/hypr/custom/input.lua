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
