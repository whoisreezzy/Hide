#!/bin/zsh
# Builds Hide in Release mode to build/Hide.app.
# Signs with the first Apple Development certificate, or ad hoc if there is none.
# macOS resets the app's permissions after each ad hoc rebuild.
set -euo pipefail
cd "${0:A:h}"

identity=$(security find-identity -v -p codesigning | awk '/Apple Development/ { print $2; exit }')
settings=(ONLY_ACTIVE_ARCH=YES CODE_SIGN_STYLE=Manual DEVELOPMENT_TEAM= "CODE_SIGN_IDENTITY=${identity:--}")
# With the hardened runtime, an ad hoc app can't load the embedded Sparkle framework.
[[ -n $identity ]] || settings+=(ENABLE_HARDENED_RUNTIME=NO)

xcodebuild -quiet -project Hide.xcodeproj -scheme Hide -configuration Release \
    -destination "platform=macOS,arch=$(uname -m)" -derivedDataPath build/DerivedData "${settings[@]}" build

rm -rf build/Hide.app
# Move, not copy: with two copies, macOS can relaunch the wrong one.
mv build/DerivedData/Build/Products/Release/Hide.app build/Hide.app
codesign --verify --deep --strict build/Hide.app
echo "Built $PWD/build/Hide.app (signed: ${identity:-ad hoc})"
