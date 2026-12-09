#!/usr/bin/env bash
#this belongs in Plasma-File-Manager-Addons/build-deb-arm64.sh - Version: 4
# X-Seti - December09 2026 - Builds the arm64 .deb packages (for the Orange Pi) on an x86_64 machine.

##Method list
# check_tools
# run_build

##Notes
# Runs build-deb.sh inside an arm64 Ubuntu container under QEMU emulation, so nothing is
# built on the Pi itself. Expect 1-2 hours for Dolphin.
#
#   ./build-deb-arm64.sh RELEASE [addons|dolphin|all] [--apt-from pi-apt.tgz] [--dolphin-version X.Y.Z]
#
# RELEASE is the Ubuntu release the Pi is based on (VERSION_CODENAME in its os-release),
# for example noble.
#
# --apt-from uses the Pi's own apt sources and keys, so the container gets the same
# Dolphin as the Pi (purplepi takes KDE from the Kubuntu backports PPA, not Ubuntu).
# --dolphin-version builds that Dolphin release from KDE's source with the distro's packaging,
# for a Dolphin that came from a PPA that no longer offers it (purplepi: 25.04.3, Kubuntu backports).
#
# Make the archive on the Pi and copy it here:
#   sudo tar czf ~/pi-apt.tgz /etc/apt /usr/share/keyrings
#   scp purplepi:pi-apt.tgz .
#
# Needs on Garuda/Arch:   sudo pacman -S --needed docker qemu-user-static qemu-user-static-binfmt
#                          sudo systemctl start docker
# (podman works too, if docker isn't installed.)
#
# The .deb files land in build/deb-arm64-RELEASE/. Copy them to the Pi and install with:
#   sudo apt install ./plasma-file-manager-addons_*.deb ./dolphin_*.deb
#   sudo apt-mark hold dolphin

set -euo pipefail
here="$(cd "$(dirname "$0")" && pwd)"
release="${1:-}"
what=all
aptfrom=""
dolphinver=""
shift || true
while [ $# -gt 0 ]; do
    case "$1" in
        addons|dolphin|all) what="$1" ;;
        --apt-from) aptfrom="$(realpath "$2")"; shift ;;
        --dolphin-version) dolphinver="$2"; shift ;;
        *) echo "Unknown option: $1" >&2; exit 2 ;;
    esac
    shift
done
[ -n "$release" ] || { sed -n '/^##Notes/,/^$/p' "$0" | sed 's/^# \{0,1\}//'; exit 2; }

check_tools() { #vers 1
    if command -v docker >/dev/null 2>&1; then
        ENGINE=docker
    elif command -v podman >/dev/null 2>&1; then
        ENGINE=podman
    else
        echo "Install docker or podman first (see the notes at the top of this script)." >&2
        exit 1
    fi
    if [ ! -e /proc/sys/fs/binfmt_misc/qemu-aarch64 ]; then
        echo "arm64 emulation isn't set up. Run: sudo pacman -S --needed qemu-user-static qemu-user-static-binfmt" >&2
        echo "then: sudo systemctl restart systemd-binfmt" >&2
        exit 1
    fi
}

run_build() { #vers 4
    local out="build/deb-arm64-$release"
    local aptmount=()
    [ -z "$aptfrom" ] || aptmount=(-v "$aptfrom:/pi-apt.tgz:ro")
    # The build works in a copy, so the container never writes into your checkout except $out.
    "$ENGINE" run --rm --platform linux/arm64 \
        -v "$here:/src:ro" -v "$here/$out:/out" "${aptmount[@]}" \
        -e DEBIAN_FRONTEND=noninteractive -e PFM_DOLPHIN_VERSION="$dolphinver" \
        "docker.io/library/ubuntu:$release" bash -euo pipefail -c "
            if [ -f /pi-apt.tgz ]; then
                # The Pi's sources and keys replace the container's own.
                rm -rf /etc/apt/sources.list.d
                tar xzf /pi-apt.tgz -C /
                rm -f /etc/apt/apt.conf.d/*armbian* /etc/apt/preferences.d/*armbian*
            fi
            # Add source lines for every repo (old one-line and new deb822 formats).
            for f in /etc/apt/sources.list /etc/apt/sources.list.d/*.list; do
                if [ -f \"\$f\" ]; then sed -i -E 's/^deb (.*)/deb \\1\\ndeb-src \\1/' \"\$f\"; fi
            done
            for f in /etc/apt/sources.list.d/*.sources; do
                if [ -f \"\$f\" ]; then sed -i 's/^Types: deb\$/Types: deb deb-src/' \"\$f\"; fi
            done
            # A repo without sources (e.g. Armbian's own) only gives a warning here.
            apt-get update || true
            apt-get install -y --no-install-recommends devscripts build-essential dpkg-dev quilt python3 ca-certificates curl xz-utils
            # Update again now that ca-certificates is installed: the first update can't reach
            # https repos such as Launchpad PPAs (the Pi's Dolphin comes from the Kubuntu backports PPA).
            apt-get update || true
            cp -r /src /build && rm -rf /build/build
            cd /build && ./build-deb.sh $what
            cp build/deb/*.deb /out/
            chown $(id -u):$(id -g) /out/*.deb
        "
    echo
    echo "Done. Packages in $here/$out:"
    ls -1 "$here/$out"
}

check_tools
[ -z "$aptfrom" ] || [ -f "$aptfrom" ] || { echo "No such file: $aptfrom" >&2; exit 1; }
mkdir -p "$here/build/deb-arm64-$release"
run_build
