#!/usr/bin/env bash
#this belongs in Plasma-File-Manager-Addons/install-user.sh - Version: 1
# X-Seti - December09 2026 - Installs the menu actions into ~/.local without a package.

##Method list
# (none)

##Notes
# Undo with: ./install-user.sh --remove
set -euo pipefail
here="$(cd "$(dirname "$0")" && pwd)"
bin="$HOME/.local/bin"
menus="${XDG_DATA_HOME:-$HOME/.local/share}/kio/servicemenus"
files=(pfm-image-tools pfm-move)
desktops=(pfm-image-actions.desktop pfm-move-actions.desktop)

if [ "${1:-}" = "--remove" ]; then
    for f in "${files[@]}"; do rm -f "${bin:?}/${f:?}"; done
    for d in "${desktops[@]}"; do rm -f "${menus:?}/${d:?}"; done
    echo "Removed."
    exit 0
fi

mkdir -p "$bin" "$menus"
for f in "${files[@]}"; do install -m755 "$here/file-actions/$f" "$bin/$f"; done
# Dolphin only loads user service menus that are executable.
for d in "${desktops[@]}"; do install -m755 "$here/file-actions/$d" "$menus/$d"; done
case ":$PATH:" in *":$bin:"*) ;; *) echo "Note: $bin is not in your PATH, so the menu actions can't run." ;; esac
echo "Installed. Close all Dolphin windows and open it again."
