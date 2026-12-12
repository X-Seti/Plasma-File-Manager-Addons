#!/usr/bin/env bash
#this belongs in Plasma-File-Manager-Addons/build-deb.sh - Version: 5
# X-Seti - December09 2026 - Builds the Debian packages (plasma-file-manager-addons, patched dolphin).

##Method list
# build_addons
# build_dolphin
# use_upstream_source

##Notes
# (Debian, Ubuntu, KDE neon, Kubuntu, Armbian, Orange Pi OS).
#
#   ./build-deb.sh addons    Dolphin context menu actions (plasma-file-manager-addons)
#   ./build-deb.sh dolphin   Dolphin with text that zooms with the icons
#   ./build-deb.sh all       both
#
# The .deb files land in build/deb/. Install them with: sudo apt install ./build/deb/*.deb
#
# Patches exist for Dolphin 23.08 (Ubuntu 24.04), 25.04 (Ubuntu 25.10), 25.12 (Ubuntu 26.04), 26.08 and 26.12+. Other
# versions are refused before anything is built.
#
# For another architecture (the Pi's arm64), see build-deb-arm64.sh.
#
# PFM_DOLPHIN_VERSION=25.04.3 builds that Dolphin release from KDE's source with the distro's
# packaging, for when the installed version came from a PPA that no longer has it.

set -euo pipefail
here="$(cd "$(dirname "$0")" && pwd)"
work="$here/build/deb"
mkdir -p "$work"
# No sudo when already root (inside the build-deb-arm64.sh container).
SUDO=""
[ "$(id -u)" -eq 0 ] || SUDO=sudo

build_addons() { #vers 1
    local ver=1.0.0 root="$work/addons-root"
    rm -rf "${root:?}"
    install -Dm755 "$here/file-actions/pfm-image-tools" "$root/usr/bin/pfm-image-tools"
    install -Dm755 "$here/file-actions/pfm-move" "$root/usr/bin/pfm-move"
    install -Dm644 "$here/file-actions/pfm-image-actions.desktop" "$root/usr/share/kio/servicemenus/pfm-image-actions.desktop"
    install -Dm644 "$here/file-actions/pfm-move-actions.desktop" "$root/usr/share/kio/servicemenus/pfm-move-actions.desktop"
    mkdir -p "$root/DEBIAN"
    cat > "$root/DEBIAN/control" <<CONTROL
Package: plasma-file-manager-addons
Version: $ver
Section: kde
Priority: optional
Architecture: all
Depends: bash, python3, imagemagick, kdialog, kde-cli-tools
Maintainer: Keith (X-Seti) <x-seti@users.noreply.github.com>
Homepage: https://github.com/X-Seti/Plasma-File-Manager-Addons
Description: Plasma File Manager Addons for Dolphin
 Context menu actions for Dolphin: Change Image Format, Resize Images,
 Rotate Images, Move to Parent Folder and Move to Place.
CONTROL
    dpkg-deb --root-owner-group --build "$root" "$work/plasma-file-manager-addons_${ver}_all.deb"
}

build_dolphin() { #vers 5
    for tool in dpkg-buildpackage dch; do
        command -v "$tool" >/dev/null || { echo "Install the build tools first: sudo apt install devscripts build-essential" >&2; exit 1; }
    done
    rm -rf "${work:?}/dolphin-src"
    mkdir -p "$work/dolphin-src"
    cd "$work/dolphin-src"
    apt-get source dolphin || { echo "apt-get source failed. Enable the deb-src lines in your apt sources and run 'sudo apt update'." >&2; exit 1; }
    local src base patch
    src="$(find . -maxdepth 1 -type d -name 'dolphin-*' | head -1)"
    cd "$src"
    [ -z "${PFM_DOLPHIN_VERSION:-}" ] || use_upstream_source "$PFM_DOLPHIN_VERSION"
    base="$(dpkg-parsechangelog -S Version | sed 's/^[0-9]*://; s/-[^-]*$//')"
    if dpkg --compare-versions "$base" ge 26.11.80; then
        patch="$here/dolphin-zoomtext/patches/dolphin-zoomtext-26.12.patch"
    elif dpkg --compare-versions "$base" ge 26.08; then
        patch="$here/dolphin-zoomtext/patches/dolphin-zoomtext-26.08.patch"
    elif dpkg --compare-versions "$base" ge 25.12 && dpkg --compare-versions "$base" lt 25.13; then
        patch="$here/dolphin-zoomtext/patches/dolphin-zoomtext-25.12.patch"
    elif dpkg --compare-versions "$base" ge 25.04 && dpkg --compare-versions "$base" lt 25.05; then
        patch="$here/dolphin-zoomtext/patches/dolphin-zoomtext-25.04.patch"
    elif dpkg --compare-versions "$base" ge 23.08 && dpkg --compare-versions "$base" lt 23.09; then
        patch="$here/dolphin-zoomtext/patches/dolphin-zoomtext-23.08.patch"
    else
        echo "Your distro has Dolphin $base. There is a patch for 23.08, 25.04, 25.12, 26.08 and 26.12+ only." >&2
        exit 1
    fi
    patch -p1 --dry-run -i "$patch" >/dev/null || { echo "The patch does not apply to Dolphin $base." >&2; exit 1; }

    mkdir -p debian/patches
    cp "$patch" debian/patches/pfm-zoomtext.patch
    echo pfm-zoomtext.patch >> debian/patches/series
    if [ -z "${PFM_DOLPHIN_VERSION:-}" ]; then
        DEBFULLNAME="Plasma File Manager Addons" DEBEMAIL="x-seti@users.noreply.github.com" \
            dch --local +zoomtext "Zoom text together with icons (Plasma File Manager Addons)."
    fi
    $SUDO apt-get build-dep -y dolphin
    DEB_BUILD_OPTIONS="nocheck parallel=$(nproc)" dpkg-buildpackage -us -uc -b
    mv ../*.deb "$work/"
    echo
    echo "Built. To stop apt replacing it with the stock Dolphin: sudo apt-mark hold dolphin"
}

use_upstream_source() { #vers 1
    # Swaps the distro's Dolphin source for KDE's release $1, keeping the distro's debian/
    # packaging, and leaves the shell in the new source directory.
    local ver="$1" top new_src
    top="$(cd .. && pwd)"
    new_src="$top/dolphin-$ver"
    echo "Using KDE's Dolphin $ver source with the distro's packaging"
    curl -fL -o "$top/dolphin_$ver.orig.tar.xz" \
        "https://download.kde.org/stable/release-service/$ver/src/dolphin-$ver.tar.xz"
    rm -rf "${new_src:?}"
    mkdir -p "$new_src"
    tar xf "$top/dolphin_$ver.orig.tar.xz" -C "$new_src" --strip-components=1
    cp -a debian "$new_src/"
    cd "$new_src"
    # The distro's own patches were made for its older version.
    if [ -f debian/patches/series ]; then : > debian/patches/series; fi
    # Files added or moved between versions should not stop the build.
    grep -q '^override_dh_missing' debian/rules || printf '\noverride_dh_missing:\n\tdh_missing --list-missing\n' >> debian/rules
    # Sorts above the PPA's 4:25.04.3-0ubuntu1~ubuntu25.04~ppa1 that the Pi has installed.
    DEBFULLNAME="Plasma File Manager Addons" DEBEMAIL="x-seti@users.noreply.github.com" \
        dch -v "4:$ver-0ubuntu1~ubuntu25.04~ppa1+zoomtext1" \
        "Dolphin $ver from KDE's source, zoom text together with icons (Plasma File Manager Addons)."
}

case "${1:-all}" in
    addons)  build_addons ;;
    dolphin) build_dolphin ;;
    all)     build_addons; build_dolphin ;;
    *) echo "Usage: $0 [addons|dolphin|all]" >&2; exit 2 ;;
esac
