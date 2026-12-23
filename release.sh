#!/bin/zsh
# Builds Hide and publishes it as a GitHub release that installed copies update to.
# Usage: ./release.sh 0.0.2
set -euo pipefail
cd "${0:A:h}"

repo=whoisreezzy/Hide
project=Hide.xcodeproj/project.pbxproj
version=${1:-}
[[ $version =~ '^[0-9]+\.[0-9]+\.[0-9]+$' ]] || { echo "Usage: ./release.sh 0.0.2"; exit 1 }
[[ -z $(git status --porcelain) ]] || { echo "Commit your changes first."; exit 1 }
! gh release view "v$version" --repo $repo &>/dev/null || { echo "v$version is already released."; exit 1 }

# The app has the first values in the project; MenuBarItemService keeps its own.
old_version=$(awk '/MARKETING_VERSION/ { print $3; exit }' $project)
old_build=$(awk '/CURRENT_PROJECT_VERSION/ { print $3; exit }' $project)
build=$(( ${old_build%;} + 1 ))
# Until the commit below, a failure puts the version numbers back.
trap 'git checkout -q -- $project' ERR
sed -i '' "s/MARKETING_VERSION = ${old_version}/MARKETING_VERSION = ${version};/; s/CURRENT_PROJECT_VERSION = ${old_build}/CURRENT_PROJECT_VERSION = ${build};/" $project

./build.sh
# The certificate's name is readable in the published app.
if codesign -dvv build/Hide.app 2>&1 | grep -q '^Authority=.*@'; then
    echo "The signing certificate contains an email address. Not published."
    false
fi

out=build/release
mkdir -p $out
rm -f $out/Hide-*.zip(N) $out/appcast.xml
ditto -c -k --keepParent build/Hide.app $out/Hide-$version.zip
./installer.sh build/Hide.app build/Hide.dmg
# Leave only the installed copy: with two, macOS can open the wrong one.
rm -rf build/Hide.app
build/DerivedData/SourcePackages/artifacts/sparkle/Sparkle/bin/generate_appcast --account Hide --maximum-deltas 0 \
    --download-url-prefix "https://github.com/$repo/releases/download/v$version/" $out
grep -q 'sparkle:edSignature' $out/appcast.xml

git commit -qm "Release $version" -- $project
trap - ERR
git push -q origin HEAD:dev
gh release create "v$version" build/Hide.dmg $out/Hide-$version.zip $out/appcast.xml --repo $repo --target dev --title "Hide $version" --generate-notes
