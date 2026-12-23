#!/bin/zsh
# Packs an app into a disk image with a "drag to Applications" window.
# Usage: ./installer.sh build/Hide.app build/release/Hide.dmg
# The window's layout was arranged once in Finder and saved as layout.DS_Store.
set -euo pipefail
app=${1:A}
dmg=${2:A}
cd "${0:A:h}"

root=$(mktemp -d)
trap 'rm -rf "$root"' EXIT
mkdir $root/.background
ditto $app $root/Hide.app
ln -s /Applications $root/Applications
cp Resources/Installer/background.png $root/.background/background.png
cp Resources/Installer/layout.DS_Store $root/.DS_Store

hdiutil create -quiet -volname Hide -srcfolder $root -fs HFS+ -format UDZO -ov $dmg
identity=$(security find-identity -p codesigning | awk '/"Hide"/ { print $2; exit }')
codesign --force --sign "${identity:--}" $dmg
