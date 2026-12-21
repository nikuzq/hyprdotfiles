-- Wallpaper is left to impasto's own theme_manager.py: it draws the still
-- through awww (with the transition picked in Settings -> Appearance, default
-- wipe), extracts the palette from it so the accent colour follows the
-- wallpaper, and plays video wallpapers over their poster with mpvpaper
-- (respecting the vf=deband option in scripts/theme_manager.py).
--
-- Wallpapers live in ~/.local/share/wallpapers. The stock impasto wallpapers
-- are removed by install.sh; only the ones shipped in this repo (plus any you
-- add later) are listed in the appearance panel.

-- · ricecool: freeze the wallpaper while a fullscreen game runs
--
-- mpvpaper decoding a 4K video while Vulkan hammers the same iGPU is what
-- cooks the CPU. ricecool-watch polls hyprctl and STOPs/CONTs mpvpaper on
-- fullscreen edges. Bound to hyprland.start so reloads do not stack it.
hl.on("hyprland.start", function()
    hl.exec_cmd("exec " .. os.getenv("HOME") .. "/.local/bin/ricecool-watch")
end)

-- · hyprland-infinite-desktop-v2: global Super/Alt/mouse tracker that pans the
-- floating-window canvas (see ~/scripts and custom/keybinds.lua). Same
-- hyprland.start hook as the installer uses, so reloads do not stack it.
hl.on("hyprland.start", function()
    hl.exec_cmd("python3 " .. os.getenv("HOME") .. "/scripts/infinite_desktop_core.py 1.6 > /tmp/infinite-desktop.log 2>&1")
end)
