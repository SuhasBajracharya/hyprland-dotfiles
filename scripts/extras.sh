#!/usr/bin/env bash
# Fetch pinned upstream archives and install into the installer's temporary tree.
set -euo pipefail
stage=$1
work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT
cd "$work"
curl -fsSL --retry 3 https://github.com/ful1e5/Bibata_Cursor/releases/download/v2.0.7/Bibata-Modern-Classic.tar.xz -o cursor.tar.xz
curl -fsSL --retry 3 https://codeload.github.com/ArtsyMacaw/wlogout/tar.gz/refs/tags/1.2.2 -o wlogout.tar.gz
sha256sum -c <<'SUMS'
7d3495864e5bbef02f5e77de760b2905903b63c71495a78ef6306d19a3b556d8  cursor.tar.xz
4c9204bfa19c73f51176c94c67711f54f3e393301c0809c61ae379054060fa46  wlogout.tar.gz
SUMS
bsdtar xf wlogout.tar.gz
sed -i "s/yalign = 0.9;/yalign = 0.5;/" wlogout-1.2.2/main.c
meson setup build wlogout-1.2.2 -Dman-pages=disabled -Dwerror=false
ninja -C build
install -Dm755 build/wlogout "$stage/.local/bin/wlogout"
bsdtar xf cursor.tar.xz
# The installer handles regular files individually, including cursor aliases.
mkdir -p "$stage/.local/share/icons"
cp -RL Bibata-Modern-Classic "$stage/.local/share/icons/"
