#!/usr/bin/env bash
#this belongs in Plasma-File-Manager-Addons/build-arch.sh - Version: 1
# X-Seti - December09 2026 - Builds the Arch packages (plasma-file-manager-addons, dolphin-zoomtext).

##Method list
# build_addons
# build_dolphin

##Notes
# (Arch, Garuda, EndeavourOS, Manjaro).
#
#   ./build-arch.sh addons    Dolphin context menu actions (plasma-file-manager-addons)
#   ./build-arch.sh dolphin   Dolphin with text that zooms with the icons (dolphin-zoomtext)
#   ./build-arch.sh all       both
#
# dolphin-zoomtext is built from Arch's own dolphin PKGBUILD for the version in your
# repos, with our patch added. After a Dolphin update, run './build-arch.sh dolphin' again.

set -euo pipefail
here="$(cd "$(dirname "$0")" && pwd)"
work="$here/build/arch"

build_addons() { #vers 1
    rm -rf "${work:?}/addons"
    mkdir -p "$work/addons"
    cp "$here/packaging/arch/PKGBUILD" "$here"/file-actions/* "$work/addons/"
    (cd "$work/addons" && makepkg -sif --noconfirm)
}

build_dolphin() { #vers 1
    local ver base patch
    ver="$(LC_ALL=C pacman -Si dolphin | awk -F': ' '/^Version/{print $2; exit}')"
    [ -n "$ver" ] || { echo "Could not find dolphin in the pacman repos." >&2; exit 1; }
    base="${ver%-*}"                       # 26.08.3-1 -> 26.08.3
    if [ "$(vercmp "$base" 26.11.80)" -ge 0 ]; then
        patch="$here/dolphin-zoomtext/patches/dolphin-zoomtext-26.12.patch"
    else
        patch="$here/dolphin-zoomtext/patches/dolphin-zoomtext-26.08.patch"
    fi
    echo "Building dolphin-zoomtext from Arch's dolphin $ver with $(basename "$patch")"

    rm -rf "${work:?}/dolphin"
    mkdir -p "$work"
    git clone -q https://gitlab.archlinux.org/archlinux/packaging/packages/dolphin.git "$work/dolphin"
    cd "$work/dolphin"
    git checkout -q "$ver" 2>/dev/null || git checkout -q "${ver//:/-}" 2>/dev/null \
        || echo "Note: no packaging tag $ver, using the latest PKGBUILD."
    cp "$patch" dolphin-zoomtext.patch
    python3 "$here/packaging/arch/patch-pkgbuild.py" PKGBUILD dolphin-zoomtext.patch

    # The source tarball is still checked against Arch's checksums. --skippgpcheck only
    # skips the KDE release signature, whose key most systems don't have imported.
    makepkg -sif --skippgpcheck
}

case "${1:-all}" in
    addons)  build_addons ;;
    dolphin) build_dolphin ;;
    all)     build_addons; build_dolphin ;;
    *) echo "Usage: $0 [addons|dolphin|all]" >&2; exit 2 ;;
esac
