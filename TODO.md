# TODO - Plasma File Manager Addons

## To test
- [x] dolphin-zoomtext builds and installs on Garuda (2026-12-09).
- [x] Text zoom in Details view works on Garuda (2026-12-09).
- [ ] Text zoom in Icons and Compact view, with previews on and off.
- [ ] Text zoom with "Remember display style for each folder" (per-folder zoom).
- [ ] Split view: each side keeps its own text size.
- [ ] Details view: column widths and the header follow the larger text.
- [ ] Custom view-mode font (not the system font) scales from its own size.
- [ ] Option off: text stays at the configured size at every zoom.
- [ ] Move actions appear after Move To with dolphin-zoomtext.
- [ ] Image actions on a mix of PNG, JPEG, WebP, HEIC.
- [ ] Rotate keeps EXIF data; JPEG quality after rotate.
- [ ] Move to Place: Places entries on another drive, a network share, a hidden entry.
- [ ] arm64 build for the Pi with build-deb-arm64.sh (Pi has Dolphin 25.04.3).
- [ ] 23.08 and 25.04 patches compile (not yet built).

## To do
- [ ] Commit to git and create the GitHub repo X-Seti/Plasma-File-Manager-Addons.
- [ ] Submit the zoom patch upstream (invent.kde.org, KDE bug 366367) so it doesn't need rebuilding after every Dolphin update.
- [ ] `build-rpm.sh` (Fedora, openSUSE), like Atmosphere's.
- [ ] KDE Store listing for the menu actions (account X-Seti1).

## Ideas (not decided)
- Text zoom: also scale the Places and Folders panels.
- Text zoom: a setting for how strongly text follows the icons.
- Image actions: lossless JPEG rotate (jpegtran); "Remove metadata"; "Overwrite originals" choice for format and resize.
- Image actions: progress dialog for large batches.
- Move actions: "Copy to Place..."; remember the last few destinations at the top of the list.

## Use cases
- **Reading at a distance or with tired eyes**: Ctrl+scroll in Details view makes the whole list readable, not just the icons.
- **High-resolution or TV screen**: one zoom level sets icons and text together, without changing the font in settings each time.
- **Preparing images for the web or a forum**: select photos, Resize Images to Width 1280, then Change Image Format to WebP.
- **Phone photos that show sideways**: Rotate Images > "Straighten from camera (EXIF)".
- **Unpacking archives that add an extra folder**: open the inner folder, select all, Move to Parent Folder.
- **Sorting downloads**: select files, Move to Place..., pick Pictures, Documents or a project folder from Places.
- **Same tools on every machine**: one package for the Garuda laptop (pacman) and the Pi or other Debian machines (apt).
