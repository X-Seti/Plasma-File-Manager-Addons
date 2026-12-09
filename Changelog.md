# Changelog - Plasma File Manager Addons, X-Seti

All notable changes to Plasma File Manager Addons, by X-Seti.

## [2026-12-09] - arm64 packages for the Pi; patches for Dolphin 23.08 and 25.04

### Added
- `build-deb-arm64.sh`: builds the arm64 .deb packages on the laptop, in an arm64 Ubuntu
  container under QEMU (docker or podman), for the release given (noble, questing...).
  `--apt-from pi-apt.tgz` (Version 2, run_build #vers 2) uses the Pi's own apt sources and keys,
  so the build gets the same Dolphin as the Pi (its KDE comes from the Kubuntu backports PPA).
- `build-deb-arm64.sh` Version 3 (run_build #vers 3): runs apt-get update again after installing
  ca-certificates, so https repos (the Kubuntu backports PPA the Pi's Dolphin 25.04.3 comes from)
  are seen; before, the build picked Ubuntu's own 24.12.3.
- `--dolphin-version X.Y.Z` (build-deb-arm64.sh Version 4, run_build #vers 4) and
  `PFM_DOLPHIN_VERSION` (build-deb.sh Version 4, build_dolphin #vers 4, new use_upstream_source
  #vers 1): builds that Dolphin from KDE's source with the distro's debian/ packaging. Needed for
  purplepi, whose Dolphin 25.04.3 came from the Kubuntu backports PPA, which no longer has it.
  Versioned 4:X.Y.Z-0ubuntu1~ubuntu25.04~ppa1+zoomtext1, so it upgrades the PPA package.
- Patches for Dolphin 23.08 (Ubuntu 24.04; option under Configure Dolphin > Navigation) and
  25.04 (Ubuntu 25.10). Both include the text zoom and the move actions next to Move To.

### Changed
- `build-deb.sh` (Version 3, build_dolphin #vers 3): picks the 23.08, 25.04, 26.08 or 26.12
  patch; works without sudo as root; skips the test suite and builds in parallel.

## [2026-12-09] - Move actions next to Move To

### Changed
- `dolphin-zoomtext` patch: the context menu now puts "Move to Parent Folder (../)" and
  "Move to Place..." straight after Copy To / Move To, instead of among the other actions
  (new `DolphinContextMenu::moveAddonMoveActionsToCopyMoveSection()`). With the stock Dolphin
  they stay in the actions section, as service menus can't choose their position.

## [1.0.0] - 2026-12-09 - First version

### Added
- **Text zooms with icons** (`dolphin-zoomtext`): a patch to Dolphin so zooming (Ctrl +/-,
  Ctrl+scroll, the zoom slider) scales file names and details with the icons, starting from the
  font set for each view mode. Scale follows the square root of the icon size, kept between 0.75x
  and 3x. Option: Configure Dolphin > View > General > "Zoom text together with icons" (on by
  default). Patches for Dolphin 26.08 and 26.12+ in `dolphin-zoomtext/patches/`. KDE bug 366367.
- **Image actions** (`file-actions/pfm-image-tools`, `pfm-image-actions.desktop`): Change Image
  Format (PNG, JPEG, WebP, AVIF, TIFF, BMP, GIF), Resize Images (25-200 %, set widths, custom),
  Rotate Images (90 either way, 180, flips, EXIF straighten). Format and resize write copies;
  rotate works in place through a temporary file.
- **Move actions** (`file-actions/pfm-move`, `pfm-move-actions.desktop`): Move to Parent Folder
  (../) and Move to Place..., which lists the entries of the Places panel plus "Other folder...".
  Moves go through KIO (`kioclient`).
- **Packaging**: `build-arch.sh` (plasma-file-manager-addons, and dolphin-zoomtext built from
  Arch's own dolphin PKGBUILD via `packaging/arch/patch-pkgbuild.py`), `build-deb.sh` (addons
  .deb, and a patched dolphin from `apt-get source`), `install-user.sh` (actions into ~/.local).
- File headers in the tools' usual pattern (belongs-in path, Version, X-Seti date line, Method
  list) and `#vers` on every function.
