#!/usr/bin/env bash
# One-time root step for hyprland-infinite-desktop-v2 on this host.
# The daemon reads /dev/input/event* directly (python-evdev); those nodes are
# root:input 0660, so nik must be in the input group. Membership only applies
# at the next login, so this also adds a temporary ACL on the current device
# nodes to make the daemon usable immediately.
set -euo pipefail
TARGET="${TARGET_USER:-nik}"
usermod -aG input "$TARGET"
for dev in /dev/input/event*; do
    setfacl -m "u:${TARGET}:rw" "$dev" 2>/dev/null || true
done
echo "OK: $TARGET added to input group (log out/in to make it permanent); current event nodes granted via ACL."
