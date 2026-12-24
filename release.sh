#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
APP=build/MouseInvert.app
[ -d "$APP" ] || { echo "Run ./build.sh first." >&2; exit 1; }
VERSION=$(/usr/libexec/PlistBuddy -c 'Print CFBundleShortVersionString' "$APP/Contents/Info.plist")
ZIP="MouseInvert-$VERSION.zip"
STAGE=$(mktemp -d "$PWD/release-stage.XXXXXX")
trap 'rm -rf "$STAGE"' EXIT
PAYLOAD="$STAGE/payload"
mkdir "$PAYLOAD"
ditto "$APP" "$PAYLOAD/MouseInvert.app"
cp install-user.sh "$PAYLOAD/install.sh"
cp uninstall.sh "$PAYLOAD/"
chmod +x "$PAYLOAD/install.sh" "$PAYLOAD/uninstall.sh"
ditto -c -k --sequesterRsrc "$PAYLOAD" "$STAGE/$ZIP"
mv -f "$STAGE/$ZIP" "$ZIP"
echo "Created $ZIP with the app, install.sh and uninstall.sh"
unzip -l "$ZIP"
