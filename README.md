# Plasma File Manager Addons - X-Seti (Mooheda)

Additions for Dolphin, the Plasma file manager, packaged for Arch-based and Debian-based systems.

## What's included

| Addon | Package | What it does |
|---|---|---|
| Text zooms with icons | `dolphin-zoomtext` | Zooming with Ctrl +/−, Ctrl+scroll or the zoom slider scales file names and details together with the icons, like zooming a web page. Ctrl+0 resets both. |
| Change Image Format | `plasma-file-manager-addons` | Right-click images: convert to PNG, JPEG, WebP, AVIF, TIFF, BMP or GIF. Writes a copy beside each original. |
| Resize Images | `plasma-file-manager-addons` | Resize to 25–200 %, a set width, or a custom size. Writes a copy such as `photo_50pct.jpg`. |
| Rotate Images | `plasma-file-manager-addons` | Rotate 90° either way or 180°, flip, or straighten from the camera's EXIF orientation. Works in place. |
| Move to Parent Folder (../) | `plasma-file-manager-addons` | Moves the selection up one folder. |
| Move to Place… | `plasma-file-manager-addons` | Moves the selection to a folder picked from your Places panel, or any other folder. |

Moves go through KIO, so name clashes get Dolphin's usual "already exists" dialog.

## Text zoom

Dolphin has never scaled text with zoom ([KDE bug 366367](https://bugs.kde.org/show_bug.cgi?id=366367), open since 2016), and it has no plugin hook for it, so this is a patch to Dolphin itself.

- Text is at your configured size at the view mode's default icon size (32 px in Icons, 16 px in Compact and Details).
- It scales with the square root of the icon size: twice the icon size gives about 1.4× the text. The scale stays between 0.75× and 3×.
- It respects the font you set for each view mode.
- You can switch it off under **Configure Dolphin → View → General → Zoom: Zoom text together with icons**.

Patches are in `dolphin-zoomtext/patches/`, one for Dolphin 26.08 and one for 26.12 and later. The build scripts pick the right one.

## Building

### Arch, Garuda, EndeavourOS, Manjaro

```
./build-arch.sh addons     # the context menu actions
./build-arch.sh dolphin    # dolphin-zoomtext, replaces the stock dolphin package
./build-arch.sh all        # both
```

`dolphin-zoomtext` is built from Arch's own dolphin PKGBUILD for the version in your repos, with the patch added. When Dolphin is updated in the repos, run `./build-arch.sh dolphin` again. To go back to the stock Dolphin: `sudo pacman -S dolphin`.

### Debian, Ubuntu, KDE neon, Armbian

```
./build-deb.sh addons
./build-deb.sh dolphin     # needs deb-src enabled, devscripts, and Dolphin 26.08 or newer
sudo apt install ./build/deb/*.deb
```

After installing the patched Dolphin, `sudo apt-mark hold dolphin` stops apt replacing it.

### Just the menu actions, for your user only

```
./install-user.sh            # installs into ~/.local
./install-user.sh --remove
```

Close all Dolphin windows and reopen Dolphin to see new menu entries.

## Requirements

- Menu actions: `imagemagick`, `kdialog`, `kde-cli-tools` (for `kioclient`), `python3`.
- Dolphin patch: the normal Dolphin build dependencies, which the build scripts install.

## Licence

GPL-2.0-or-later, the same as Dolphin.
