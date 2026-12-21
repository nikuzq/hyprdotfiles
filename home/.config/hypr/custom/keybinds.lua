-- ╭──────────────────────────────────────────────────────────────────────────╮
-- │   I N F I N I T E   D E S K T O P   ·   l o c a l   o v e r r i d e      │
-- ╰──────────────────────────────────────────────────────────────────────────╯

-- Keybinds for hyprland-infinite-desktop-v2
-- (github.com/sarodscommits/hyprland-infinitie-desktop-v2, commit 38da6c85d729a310f34bba38df6689b87ee364d2).
-- The scripts live in ~/scripts; the daemon is started from custom/autostart.lua.
--
-- The upstream installer appends SUPER+Z/X, SUPER+arrows etc. straight into
-- hyprland.lua, where they collide with impasto's own binds (Z = scratchpad,
-- X = session menu, arrows = focus/move, H/K/L = cheatsheet/board/lock, ...).
-- Here they are remapped to free combinations instead, using the installer's
-- own fallback keys where they exist, so every one is unique:
--
--   workspaces        SUPER+MINUS / SUPER+EQUAL   (were Z / X)
--   send to workspace SUPER+SHIFT+COMMA / SUPER+SHIFT+X
--   toggle float/tile SUPER+D
--   navigate          SUPER+ALT+MINUS / EQUAL / UP / DOWN
--   move tiled        SUPER+ALT+H / L / K / J
--   move floating     SUPER+SHIFT+CTRL+LEFT/RIGHT, SUPER+SHIFT+K/J
--   resize            SUPER+CTRL+H / L / UP / DOWN

local mainMod = "SUPER"

hl.bind(mainMod .. " + MINUS",         hl.dsp.focus({ workspace = "-1" }), { description = "Infinite desktop · Previous workspace" })
hl.bind(mainMod .. " + EQUAL",         hl.dsp.focus({ workspace = "+1" }), { description = "Infinite desktop · Next workspace" })
hl.bind(mainMod .. " + SHIFT + COMMA", hl.dsp.window.move({ workspace = "-1" }), { description = "Infinite desktop · Move window to previous workspace" })
hl.bind(mainMod .. " + SHIFT + X",     hl.dsp.window.move({ workspace = "+1" }), { description = "Infinite desktop · Move window to next workspace" })

hl.bind(mainMod .. " + D", hl.dsp.exec_cmd("python3 ~/scripts/floating_tile_toggle.py"), { description = "Infinite desktop · Toggle floating/tiled (all windows)" })

hl.bind(mainMod .. " + ALT + MINUS", hl.dsp.exec_cmd("python3 ~/scripts/navigate_windows.py left"),  { description = "Infinite desktop · Navigate window (left)" })
hl.bind(mainMod .. " + ALT + EQUAL", hl.dsp.exec_cmd("python3 ~/scripts/navigate_windows.py right"), { description = "Infinite desktop · Navigate window (right)" })
hl.bind(mainMod .. " + ALT + UP",    hl.dsp.exec_cmd("python3 ~/scripts/navigate_windows.py up"),    { description = "Infinite desktop · Navigate window (up)" })
hl.bind(mainMod .. " + ALT + DOWN",  hl.dsp.exec_cmd("python3 ~/scripts/navigate_windows.py down"),  { description = "Infinite desktop · Navigate window (down)" })

hl.bind(mainMod .. " + ALT + H", hl.dsp.exec_cmd("python3 ~/scripts/move_window_tiled.py left"),  { description = "Infinite desktop · Move tiled window (left)" })
hl.bind(mainMod .. " + ALT + L", hl.dsp.exec_cmd("python3 ~/scripts/move_window_tiled.py right"), { description = "Infinite desktop · Move tiled window (right)" })
hl.bind(mainMod .. " + ALT + K", hl.dsp.exec_cmd("python3 ~/scripts/move_window_tiled.py up"),    { description = "Infinite desktop · Move tiled window (up)" })
hl.bind(mainMod .. " + ALT + J", hl.dsp.exec_cmd("python3 ~/scripts/move_window_tiled.py down"),  { description = "Infinite desktop · Move tiled window (down)" })

hl.bind(mainMod .. " + SHIFT + CTRL + LEFT",  hl.dsp.exec_cmd("python3 ~/scripts/move_window.py left"),  { repeating = true, description = "Infinite desktop · Move floating window (left)" })
hl.bind(mainMod .. " + SHIFT + CTRL + RIGHT", hl.dsp.exec_cmd("python3 ~/scripts/move_window.py right"), { repeating = true, description = "Infinite desktop · Move floating window (right)" })
hl.bind(mainMod .. " + SHIFT + K",            hl.dsp.exec_cmd("python3 ~/scripts/move_window.py up"),    { repeating = true, description = "Infinite desktop · Move floating window (up)" })
hl.bind(mainMod .. " + SHIFT + J",            hl.dsp.exec_cmd("python3 ~/scripts/move_window.py down"),  { repeating = true, description = "Infinite desktop · Move floating window (down)" })

hl.bind(mainMod .. " + CTRL + H",    hl.dsp.exec_cmd("python3 ~/scripts/resize_window.py left"),  { repeating = true, description = "Infinite desktop · Resize window (left)" })
hl.bind(mainMod .. " + CTRL + L",    hl.dsp.exec_cmd("python3 ~/scripts/resize_window.py right"), { repeating = true, description = "Infinite desktop · Resize window (right)" })
hl.bind(mainMod .. " + CTRL + UP",   hl.dsp.exec_cmd("python3 ~/scripts/resize_window.py up"),    { repeating = true, description = "Infinite desktop · Resize window (up)" })
hl.bind(mainMod .. " + CTRL + DOWN", hl.dsp.exec_cmd("python3 ~/scripts/resize_window.py down"),  { repeating = true, description = "Infinite desktop · Resize window (down)" })
