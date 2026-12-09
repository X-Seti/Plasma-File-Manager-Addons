#!/usr/bin/env python3
#this belongs in Plasma-File-Manager-Addons/packaging/arch/patch-pkgbuild.py - Version: 1
# X-Seti - December09 2026 - Turns Arch's dolphin PKGBUILD into dolphin-zoomtext.

##Method list
# append_to_array

"""Turn Arch's official dolphin PKGBUILD into dolphin-zoomtext.

Usage: patch-pkgbuild.py PKGBUILD PATCHFILE_NAME
"""
import re
import sys

path, patch_name = sys.argv[1], sys.argv[2]
text = open(path).read()

# Upstream uses $pkgname for the tarball and source directory; pin those to "dolphin".
text = text.replace("${pkgname}", "dolphin").replace("$pkgname", "dolphin")
text, n = re.subn(r"^pkgname=.*$",
                  "pkgname=dolphin-zoomtext\nprovides=(dolphin)\nconflicts=(dolphin)",
                  text, count=1, flags=re.M)
if n != 1:
    sys.exit("patch-pkgbuild: no pkgname= line found")
text = re.sub(r"^pkgdesc=(['\"])(.*?)\1",
              r"pkgdesc=\1\2 (Plasma File Manager Addons: text zooms with icons)\1",
              text, count=1, flags=re.M)


def append_to_array(text, name, value): #vers 1
    pattern = re.compile(r"^(%s=\()(.*?)(\))" % re.escape(name), re.M | re.S)
    m = pattern.search(text)
    if not m:
        return text, False
    body = m.group(2).rstrip()
    new = m.group(1) + body + ("\n        " if "\n" in body else " ") + value + m.group(3)
    return text[:m.start()] + new + text[m.end():], True


text, ok = append_to_array(text, "source", patch_name)
if not ok:
    sys.exit("patch-pkgbuild: no source=() array found")
for sums in re.findall(r"^(\w+sums)=\(", text, flags=re.M):
    text, _ = append_to_array(text, sums, "'SKIP'")

apply_line = '  patch -d dolphin-$pkgver -p1 -i "$srcdir/%s"\n' % patch_name
if re.search(r"^prepare\(\)\s*\{", text, flags=re.M):
    text = re.sub(r"^(prepare\(\)\s*\{\n)", lambda m: m.group(1) + apply_line, text, count=1, flags=re.M)
else:
    text = re.sub(r"^(build\(\)\s*\{)", lambda m: "prepare() {\n" + apply_line + "}\n\n" + m.group(1), text, count=1, flags=re.M)

open(path, "w").write(text)
