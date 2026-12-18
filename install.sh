#!/usr/bin/env bash
# ╭──────────────────────────────────────────────────────────────────────────╮
# │   I N S T A L L                                                          │
# │   my modified impasto dotfiles · home/ into $HOME, system/ into /        │
# ╰──────────────────────────────────────────────────────────────────────────╯
#
# Copies the files in this repository over an existing impasto install:
#   home/   -> $HOME    (no root needed)
#   system/ -> /        (via sudo, unless you are already root)
#
# Existing files that would be replaced are first saved under
# ~/.local/state/impasto-dotfiles/backups/<timestamp>/. Files that already
# match are left alone, so running it twice is harmless.
#
# Usage: ./install.sh [--dry-run] [--no-system] [--help]

set -euo pipefail

REPO=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
DRY=0
DO_SYSTEM=1
BACKUP=${XDG_STATE_HOME:-$HOME/.local/state}/impasto-dotfiles/backups/$(date +%Y%m%d-%H%M%S)

usage() {
    cat <<EOF
usage: ./install.sh [options]

  -n, --dry-run     show what would change, write nothing
      --no-system   only copy home/ into \$HOME (skip the SDDM file)
  -h, --help        this text

Copies home/ into \$HOME, system/ into / (sudo), and removes the stock
impasto wallpapers listed in stock-wallpapers.txt before installing the
wallpapers in home/.local/share/wallpapers/.

Existing files are backed up to:
  $BACKUP
EOF
}

while (($#)); do
    case $1 in
        -n|--dry-run) DRY=1 ;;
        --no-system) DO_SYSTEM=0 ;;
        -h|--help) usage; exit 0 ;;
        *) echo "install.sh: unknown option: $1" >&2; usage >&2; exit 2 ;;
    esac
    shift
done

say() { printf '%s\n' "$*"; }
run() {
    if ((DRY)); then say "  would: $*"; else "$@"; fi
}

# ── stock impasto wallpapers ────────────────────────────────────────────────
# The upstream jpegs are not wanted here; only the wallpapers shipped in this
# repo (and whatever you add later) should show up in the picker.
WALLPAPERS=${XDG_DATA_HOME:-$HOME/.local/share}/wallpapers
STOCK=$REPO/stock-wallpapers.txt
if [[ -f $STOCK && -d $WALLPAPERS ]]; then
    STOCK_REMOVED=0
    while IFS= read -r rel; do
        [[ -n $rel ]] || continue
        # never delete a file this repo ships itself
        [[ -e $REPO/home/.local/share/wallpapers/$rel ]] && continue
        target=$WALLPAPERS/$rel
        [[ -e $target || -L $target ]] || continue
        if ((DRY)); then
            say "  would remove stock wallpaper ~/.local/share/wallpapers/$rel"
        else
            rm -f "$target"
        fi
        STOCK_REMOVED=$((STOCK_REMOVED + 1))
    done < "$STOCK"
    if ((!DRY)) && ((STOCK_REMOVED)); then
        find "$WALLPAPERS" -mindepth 1 -type d -empty -delete 2>/dev/null || true
    fi
    if ((STOCK_REMOVED)); then
        if ((DRY)); then
            say "== would remove $STOCK_REMOVED stock impasto wallpapers"
        else
            say "== removed $STOCK_REMOVED stock impasto wallpapers from ~/.local/share/wallpapers"
        fi
    fi
fi

backup_home_file() { # $1 = path
    [[ -e $1 ]] || return 0
    run install -D -m "$(stat -c %a "$1")" "$1" "$BACKUP/home/${1#"$HOME"/}"
}

backup_system_file() { # $1 = path
    [[ -e $1 ]] || return 0
    local dst=$BACKUP/system/${1#/}
    if ((DRY)); then
        say "  would back up $1 -> $dst"
    else
        mkdir -p "$(dirname "$dst")"
        sudo cat "$1" > "$dst"
    fi
}

HOME_CHANGED=0
HOME_UNCHANGED=0

# The Plasma login manager greeter reads its wallpaper from a world-readable
# directory this user owns; theme_manager.py refreshes current.mp4 there.
GREETER_DIR=/var/lib/impasto/greeter
TARGET_USER=${SUDO_USER:-$USER}
TARGET_GROUP=$(id -gn "$TARGET_USER" 2>/dev/null || echo "$TARGET_USER")

say "== home/ -> \$HOME"
while IFS= read -r -d '' src; do
    rel=${src#"$REPO/home/"}
    dst=$HOME/$rel
    if [[ -f $dst ]] && cmp -s "$src" "$dst"; then
        HOME_UNCHANGED=$((HOME_UNCHANGED + 1))
        continue
    fi
    mode=$(stat -c %a "$src")
    if [[ -e $dst ]]; then
        say "  replace ~/$rel"
        backup_home_file "$dst"
    else
        say "  create  ~/$rel"
    fi
    run install -D -m "$mode" "$src" "$dst"
    HOME_CHANGED=$((HOME_CHANGED + 1))
done < <(find "$REPO/home" -type f -print0 | sort -z)
say "  ($HOME_CHANGED changed, $HOME_UNCHANGED already up to date)"

if ((DO_SYSTEM)); then
    say "== system/ -> /"
    # Directory for the greeter wallpaper, owned by this user so theme_manager
    # can update it without root on every change.
    if [[ -d $GREETER_DIR && -w $GREETER_DIR && -O $GREETER_DIR ]]; then
        :
    elif ((DRY)); then
        say "  would create $GREETER_DIR (owner $TARGET_USER)"
    elif [[ $EUID -eq 0 ]]; then
        mkdir -p "$GREETER_DIR"
        chown "$TARGET_USER:$TARGET_GROUP" "$GREETER_DIR"
        chmod 0755 "$GREETER_DIR"
    else
        say "  prepare $GREETER_DIR (sudo)"
        sudo mkdir -p "$GREETER_DIR"
        sudo chown "$TARGET_USER:$TARGET_GROUP" "$GREETER_DIR"
        sudo chmod 0755 "$GREETER_DIR"
    fi
    if [[ -d $REPO/system ]]; then
        while IFS= read -r -d '' src; do
            rel=${src#"$REPO/system/"}
            dst=/$rel
            if [[ -f $dst ]] && cmp -s "$src" "$dst" 2>/dev/null; then
                say "  ~/$rel already up to date"
                continue
            fi
            mode=$(stat -c %a "$src")
            if [[ $EUID -ne 0 ]]; then
                say "  replace $dst (sudo)"
            else
                say "  replace $dst"
            fi
            backup_system_file "$dst"
            if ((DRY)); then
                say "  would: sudo install -D -m $mode $rel -> $dst"
            elif [[ $EUID -eq 0 ]]; then
                install -D -m "$mode" "$src" "$dst"
            else
                sudo install -D -m "$mode" "$src" "$dst"
            fi
        done < <(find "$REPO/system" -type f -print0 | sort -z)
    fi
else
    say "== system/ skipped (--no-system)"
fi

if ((DRY)); then
    say "dry run: nothing written"
elif [[ -d $BACKUP ]]; then
    say "backups: $BACKUP"
fi
# Mirror the current wallpaper into the greeter directory right away.
if ((!DRY)) && [[ -f $HOME/.config/quickshell/scripts/theme_manager.py ]] \
        && command -v python3 >/dev/null 2>&1; then
    python3 "$HOME/.config/quickshell/scripts/theme_manager.py" extract-colors >/dev/null 2>&1 || true
fi
say "done. Restart the shell (quickshell / hyprctl reload) to pick up QML and Hyprland changes."
