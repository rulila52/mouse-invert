#!/bin/bash
set -e
cd "$(dirname "$0")"

APP=build/MouseInvert.app
TARGET="$(uname -m)-apple-macosx13.0"

# Build only; do not quit or launch the installed application.
if pgrep -f '/build/MouseInvert\.app/Contents/MacOS/MouseInvert$' >/dev/null; then
  echo "Quit the build copy of MouseInvert before replacing it." >&2
  exit 1
fi

mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
cp Info.plist "$APP/Contents/Info.plist"
cp AppIcon.icns "$APP/Contents/Resources/AppIcon.icns"

# Кэш модулей держим локально, чтобы не зависеть от ~/.cache
export CLANG_MODULE_CACHE_PATH="$PWD/build/.modulecache"

# Use the active Xcode/CLT SDK and compiler together. Do not silently select
# an older SDK from CommandLineTools when a newer Xcode is active.
SDK=$(xcrun --sdk macosx --show-sdk-path)
SDK_VERSION=$(xcrun --sdk macosx --show-sdk-version)
echo "Building with macOS SDK $SDK_VERSION (deployment target $TARGET)"
xcrun --sdk macosx swiftc -sdk "$SDK" -target "$TARGET" -parse-as-library MouseInvert.swift -o "$APP/Contents/MacOS/MouseInvert"
echo "Build complete. Run ./install.sh to install and launch it."
