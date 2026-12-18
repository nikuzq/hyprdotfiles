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

## What's changed

Derived from impasto commit `311b808` (2026-11-15), then tweaked locally.

- **Theme manager** (`theme_manager.py`): `vf=deband` added to mpvpaper options;
  cava colour stops rewritten as a dark-pupil iris gradient (amber bottom,
  accent top) instead of the lifted palette colours.
- **Palettes** (`theme/Palettes.qml`): added a custom `void_magenta` palette
  ("Void Blue") built around accent `#2b77b7`.
- **Quickshell**: bar/island button and session panel tweaks, desktop
  inspector/widget/lyrics face layout tweaks, lock screen motion + power chip
  accent colours, settings session section changes.
- **Hyprland**: custom glass/terminal presets in `modules/look.lua` (hyprglass
  `glisse` / `pomme` inheritance), extra keybind overrides, and `custom/`
  (`env.lua`, `input.lua` with US/RU layout on Alt+Shift, `autostart.lua`
  starting an mpvpaper video wallpaper + `ricecool-watch`). The looping video
  itself is in `home/.local/share/wallpapers/`
  (`furina-midnight-meadow-genshin-impact-moewalls-com.mp4`, copied from the
  Steam Workshop original).
- **Kitty**: same look as the old alacritty config, hardcoded `#0c1418`
  background, opacity 0.45, cursor trail, no remote control includes.
- **Fastfetch**: plain built-in Arch logo instead of the animated greeting,
  packages line removed.
- **GTK 3/4**: Nordzy-cursors, kora-grey icons, JetBrainsMono Nerd Font 10.
- **SDDM** (`PowerRow.qml`): armed session chips use the theme accent instead
  of the red `indicatorBad`.
- **Extras** (`home/.local/bin/`): `ricecool` and `ricecool-watch` freeze the
  mpvpaper wallpaper while a fullscreen game runs.

## License

The modified files are derived from impasto, which is GPL-3.0; see `LICENSE`.
The upstream project keeps its own installer (`./setup`) for everything not
covered here.
