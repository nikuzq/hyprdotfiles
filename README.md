# impasto-dotfiles

My personal modifications to [impasto](https://github.com/andreumassanet/impasto)
(the Hyprland/Quickshell shell), plus an installer that lays them over a stock
impasto install.

The tree mirrors the upstream layout: `home/` goes into `$HOME`, `system/`
goes into `/`.

## Install

```bash
git clone git@github.com:nikuzq/impasto-dotfiles.git
cd impasto-dotfiles
./install.sh            # home/ into $HOME, system/ into / (asks for sudo)
./install.sh --dry-run  # show what would change first
./install.sh --no-system  # skip the SDDM theme file
```

The first time, install impasto itself (its `./setup install`) and then run
this. Every file that gets replaced is copied to
`~/.local/state/impasto-dotfiles/backups/<timestamp>/` first, and files that
already match are skipped.

The installer also removes impasto's 34 stock wallpapers (listed in
`stock-wallpapers.txt`) from `~/.local/share/wallpapers` and drops in the
wallpapers kept in `home/.local/share/wallpapers/`:
`Columbina 1080p.mp4`,
`columbina-void.mp4` (1080p30 center-cropped from Steam's 2340x1080 60fps),
`furina-midnight-meadow-genshin-impact-moewalls-com.mp4`,
`wavy-grass.mp4` (1080p30 transcode of the Steam 4K60 original),
`维尔仃.mp4` (1080p30 CRF 26 transcode of the Steam 4K60 original, 74M),
`int-hill.jpg`, `int-hill-dark.jpg`, `layan.png` and `layan-light.png`
(the last four pulled out of their Wallpaper Engine folders so they sit at
the top level of the picker). Add more files there, commit and re-run the
installer to carry them to another machine.

## What's changed

Derived from impasto commit `311b808` (2026-11-15), then tweaked locally.

- **Theme manager** (`theme_manager.py`): `vf=deband` added to mpvpaper options;
  cava colour stops rewritten as a dark-pupil iris gradient (amber bottom,
  accent top) instead of the lifted palette colours; `restore` now paints the
  still before starting mpvpaper, so a video wallpaper is not hidden behind
  its poster at login or on a newly connected monitor; `stop_motion` force-kills
  any mpvpaper that ignores SIGTERM so switching wallpapers never leaves an old
  video stacked over the new one.
- **Palettes** (`theme/Palettes.qml`): added a custom `void_magenta` palette
  ("Void Blue") built around accent `#2b77b7`.
- **Quickshell**: bar/island button and session panel tweaks, desktop
  inspector/widget/lyrics face layout tweaks, lock screen motion + power chip
  accent colours, settings session section changes.
- **Clipboard module** (`bar/modules/ClipboardModule.qml`,
  `bar/island/ClipboardPanel.qml`): a bar chip showing the history count (and
  the last three copies in its detail card) over a deck panel laid out like
  the notes grid, on plain surface cards with the interface font instead of
  sticky paper. Arrows ring a card, Ctrl+C copies it back and closes, Delete
  forgets it, Clear wipes the history. Bound to `Super + C`; `Super + V` keeps
  opening the launcher's clipboard mode.
- **Hyprland**: custom glass/terminal presets in `modules/look.lua` (hyprglass
  `glisse` / `pomme` inheritance), extra keybind overrides, and `custom/`
  (`env.lua`, `input.lua` with US/RU layout on Alt+Shift and hypr-dynamic-cursors
  tilt mode, `autostart.lua` starts `ricecool-watch` and the infinite-desktop
  daemon, `keybinds.lua` remaps the infinite-desktop keys around impasto's,
  `look.lua` puts hyprglass on the bar and dock layers).
  The cursor is the
  Nordzy theme (`Hyprcursor` vector plus XCursor fallback in
  `~/.icons/Nordzy-cursors`) at 24 px, set through `HYPRCURSOR_THEME` /
  `XCURSOR_THEME` in `custom/env.lua`. `CompositorService.qml` treats
  `cursorColor: "external"` as "leave the pointer to the theme", so the shell
  no longer rebuilds the recoloured impasto cursor; picking a colour chip in
  Settings → Input → Pointer switches back to it.
  Wallpaper switching stays on impasto's own
  `theme_manager.py`: the still is drawn by awww with the transition picked in
  Settings → Appearance, the palette is re-extracted from the wallpaper so the
  accent colour follows it (Adaptive), and videos play over their poster with
  mpvpaper.
- **Kitty**: same look as the old alacritty config, `#0c1418` fallback
  background, opacity 0.45 (theme_manager's glass ground matches), cursor
  trail, remote-control socket, and `include` of the generated
  `kitty-palette.conf` / `kitty-ground.conf`. The terminal keeps a neutral
  dark background and neutral text from the wallpaper palette; only cursor,
  selection, tabs and the accent ANSI slots follow the accent live.
- **Fastfetch**: plain built-in Arch logo instead of the animated greeting,
  packages line removed.
- **GTK 3/4**: Nordzy-cursors, kora-grey icons, JetBrainsMono Nerd Font 10.
- **SDDM impasto theme** (`system/usr/share/sddm/themes/impasto/`): the login
  screen follows the desktop instead of showing the stock painting and blue
  accent. `Main.qml` plays `/var/lib/impasto/greeter/current.mp4` looped
  (QtMultimedia) behind the lock screen's blur, with `current.jpg` (the
  video's first frame, or the still itself) as the fallback until decode and
  if playback fails, and the shipped `background.jpg` if the mirror is
  missing. The PowerRow tweak stays: armed session chips use the theme accent
  instead of the red `indicatorBad`. `components/Theme.qml` loads
  `/var/lib/impasto/greeter/palette.json` (world-readable, written by
  `theme_manager.py` on every palette push and wallpaper change) so the
  selection, cursor and focus rings use the wallpaper's accent; island
  colours stay black/white.
- **Greeter mirror** (`/var/lib/impasto/greeter`, owned by the user):
  `theme_manager.py` refreshes `current.mp4` (videos copied as is; stills
  rendered as a 4s 1080p30 clip), `current.jpg` and `palette.json` whenever
  the wallpaper or palette changes, so no root is needed per change.
  `install.sh` creates that folder owned by the user. The old
  `system/etc/plasmalogin.conf` is kept for reference only, SDDM is the login
  manager.
- **Hermes CLI** (`home/.hermes/skins/impasto.yaml`): an `impasto` Hermes skin
  matching the palette (near-black ground, light text, muted grey chrome, accent
  on the prompt, response bars and tool markers, stock logo and caduceus
  recoloured, no gold left). `theme_manager.py` regenerates it on every palette
  push alongside kitty's palette, so the CLI follows wallpaper changes live (the
  Hermes gateway watches the skin file); `hermes config set display.skin impasto`
  activates it. Listed as "Hermes" in Settings -> Appearance theme targets.
- **Bar and dock glass** (`home/.config/quickshell/theme/Theme.qml`,
  `home/.config/quickshell/bar/widgets/WorkspacesWidget.qml`,
  `home/.config/hypr/custom/look.lua`): bar and dock use the **Glass** ground
  (settings `surfaceStyle: "glass"`, `dockGround: "glass"`), redefined to be
  kitty's actual glass: the palette background (`#13161a` in this theme) at
  kitty's 0.45 `background_opacity`, with the QML `GlassSheen` rim removed so
  it is not doubled. `custom/look.lua` enables hyprglass on layers and
  whitelists `impasto-bar` and `impasto-dock` with `mask_mode = "contour"`
  and a `terminal-ui` preset that inherits kitty's `terminal` preset
  (`glisse`/`pomme`) with a thinner 8 px / 18 px lens for 32 px capsules. The
  workspace strip switches to light ink on glass (white active pill, muted
  occupied, dim empty) because the palette accent is too dark over the glass.
  Control-centre panels in the bar layer pick up the same contour glass.
- **Infinite desktop** (`home/scripts/`, `home/.config/hypr/custom/keybinds.lua`):
  upstream [hyprland-infinitie-desktop-v2](https://github.com/sarodscommits/hyprland-infinitie-desktop-v2)
  commit `38da6c8` scripts copied to `~/scripts` (MIT, see
  `home/scripts/LICENSE-hyprland-infinite-desktop`), set up impasto-style in
  `custom/` instead of patching `hyprland.lua`: the Super/Alt/mouse tracker is
  started on `hyprland.start` and its keys are remapped to combinations free
  in impasto (`Super+Minus/Equal` workspaces, `Super+D` float/tile all,
  `Super+Alt+arrows/HJKL` navigate and move tiled, `Super+Shift+K/J` and
  `Super+Shift+Ctrl+arrows` move floating, `Super+Ctrl+H/L/arrows` resize).
  Reading `/dev/input` needs the user in the `input` group
  (`home/scripts/setup-input-group.sh` or `sudo usermod -aG input nik`, then
  re-login; the helper also ACLs the current event nodes so it works before
  logging out); the `hyprctl`-driven keys work without it.
- **Extras** (`home/.local/bin/`): `ricecool` and `ricecool-watch` freeze the
  mpvpaper wallpaper while a fullscreen app is on the workspace currently on
  screen (transparent `kitty` is ignored; fullscreen apps on other workspaces
  do not count). mpvpaper's own `--auto-pause`/`--auto-mode full` flags are off
  so that script is the only thing pausing the video.

## License

The modified files are derived from impasto, which is GPL-3.0; see `LICENSE`.
The upstream project keeps its own installer (`./setup`) for everything not
covered here.
