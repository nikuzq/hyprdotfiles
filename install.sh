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
      --no-system   only copy home/ into \$HOME (skip /usr/share/sddm/...)
  -h, --help        this text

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
say "done. Restart the shell (quickshell / hyprctl reload) to pick up QML and Hyprland changes."
