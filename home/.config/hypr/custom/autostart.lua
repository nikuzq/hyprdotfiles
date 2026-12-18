-- Wallpaper: a Wallpaper Engine video, drawn as a layer surface by mpvpaper.
--
-- linux-wallpaperengine from the AUR is an X11-only build here (no
-- zwlr_layer_shell strings, dies on "No GLX display"), so on Wayland it can
-- only open a window. mpvpaper does the same job natively as a layer surface.
--
-- Bound to hyprland.start so it runs once per session: a bare hl.exec_cmd at
-- file scope runs on every `hyprctl reload`, which spawns duplicates.
-- awww (impasto's wallpaper daemon) shares the background layer, so it is
-- stopped first; the palette is fixed now, so nothing depends on it.
local VIDEO = "/home/nik/.local/share/Steam/steamapps/workshop/content/431960/3718575091/furina-midnight-meadow-genshin-impact-moewalls-com.mp4"

hl.on("hyprland.start", function()
    hl.exec_cmd("awww kill")
    hl.exec_cmd('pkill -x mpvpaper; mpvpaper -o "loop --no-audio --hwdec=auto --panscan=1.0 --vf=deband=1thr=0.04:2thr=0.04:3thr=0.04:4thr=0.04:range=24:blur=true" ALL ' .. ("%q"):format(VIDEO))
end)

-- · ricecool: freeze the wallpaper while a fullscreen game runs
--
-- mpvpaper decoding a 4K video while Vulkan hammers the same iGPU is what
-- cooks the CPU. ricecool-watch polls hyprctl and STOPs/CONTs mpvpaper on
-- fullscreen edges. Bound to hyprland.start so reloads do not stack it.
hl.on("hyprland.start", function()
    hl.exec_cmd("exec " .. os.getenv("HOME") .. "/.local/bin/ricecool-watch")
end)
