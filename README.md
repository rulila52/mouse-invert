# MouseInvert

A small macOS app that lets you invert the direction of mouse wheel scrolling and smooth scrolling.

MouseInvert runs in the menu bar without opening a separate window.

## Features

- Invert the scroll direction.
- Smooth mouse wheel scrolling.
- Save settings between launches.
- Manage the app from the macOS menu bar.

## Requirements

- macOS 13 or later.
- Xcode Command Line Tools (for `swiftc`).
- Accessibility permission, required to intercept and post scroll events.

## Building from Source

The whole app is a single Swift file plus an `Info.plist` and an icon. To build the app bundle without launching it:

```bash
./build.sh
```

The script assembles `build/MouseInvert.app` from the sources in the repository root (`MouseInvert.swift`, `Info.plist`, `AppIcon.icns`) without launching it. The `build/` directory is a disposable artifact and is not tracked by git.

To build manually without the script:

```bash
mkdir -p build/MouseInvert.app/Contents/MacOS build/MouseInvert.app/Contents/Resources
cp Info.plist build/MouseInvert.app/Contents/Info.plist
cp AppIcon.icns build/MouseInvert.app/Contents/Resources/AppIcon.icns
swiftc -parse-as-library MouseInvert.swift -o build/MouseInvert.app/Contents/MacOS/MouseInvert
```

## Installation

To install the app system-wide, run:

```bash
./build.sh && ./install.sh
```

The script copies `build/MouseInvert.app` to `/Applications/MouseInvert.app`, refreshes the Launch Services registration, resets stale Accessibility grants (see note in [Getting Started](#getting-started)) and launches the installed copy. Re-run it after rebuilding to update the installed version.

Users installing from a [GitHub release](https://github.com/rulila52/mouse-invert/releases) can use the bundled user-facing `install.sh` instead of dragging the app to Applications manually — it copies the app, resets stale Accessibility grants and relaunches it.

The release installer validates the installed bundle and stages a complete replacement, so updates do not nest or merge app bundles. Future release ZIPs produced by `./release.sh` contain the app, `install.sh` and `uninstall.sh` at the archive root. Extract the ZIP and run `bash install.sh` (no source checkout or compiler needed).

## Uninstall

From the repository or extracted release:

```bash
./uninstall.sh
```

The script verifies the installed bundle identifier, stops MouseInvert and waits for it to exit, resets only its Accessibility grant, unregisters it from Launch Services and removes `/Applications/MouseInvert.app`. It aborts rather than force-killing a stuck process. Preferences, source files and build artifacts are preserved. No administrator privileges are requested; if the directory is not writable, remove the verified app manually via Finder.

## Getting Started

Install the app as described above (or just double-click `build/MouseInvert.app` to try it from the build directory). If macOS asks for permission, allow the app under **System Settings → Privacy & Security → Accessibility**. After granting permission, click **Check Access** in the app menu or restart the app.

> **Note:** Accessibility permission is tied to the app's location and signature. Grant it once for the installed copy in `/Applications`, and avoid moving the app afterwards.

Click the mouse icon in the menu bar to open the settings:

- **Invert Scroll** — reverses the scroll direction.
- **Smooth Scrolling** — smooths mouse wheel scrolling.
- **Quit** — closes the app.

> **Note:** after updating the app, macOS may revoke the Accessibility permission because the binary signature changes (the toggle stays on but has no effect). To fix it, reset the stale grant and grant access again:
>
> ```bash
> tccutil reset Accessibility com.local.MouseInvert
> ```
>
> Then relaunch the app and toggle the switch in **System Settings → Privacy & Security → Accessibility**.
>
> If you installed the app via `install.sh`, this reset happens automatically after every update.

## Limitations

- Accessibility permission is required for event interception.
- The current implementation inverts and smooths discrete mouse wheel events. Continuous scrolling events, such as those from a trackpad, pass through unchanged.
- The app is intended for local use. Code signing and notarization for distribution are not configured in this repository.

## Built With

- Swift and SwiftUI
- CoreGraphics for intercepting and posting scroll events

## SDK selection and release compatibility

For release builds use macOS SDK 26 or newer while leaving the deployment target at macOS 13. This preserves current SwiftUI/AppKit appearance on Tahoe without unnecessarily dropping older macOS versions. The build script uses the SDK and compiler of the active Xcode or Command Line Tools together via `xcrun`; it does not silently select an older SDK.

```bash
xcode-select -p
xcrun --sdk macosx --show-sdk-version
./build.sh
xcrun vtool -show-build build/MouseInvert.app/Contents/MacOS/MouseInvert
```

If several Xcodes are installed, choose the desired one for this command only (adjust the path to the installed version):

```bash
DEVELOPER_DIR="/Applications/Xcode_26.6.app/Contents/Developer" ./build.sh
```

The executable should report SDK 26+ and minos 13.0. GitHub Actions uses `macos-26` and `macos-26-intel`, checks the linked SDK, minimum target, architecture, signature and ZIP content, and publishes only after both pass. In Actions → Build macOS release → Run workflow, choose publish=true and prerelease=false for an accepted stable release, or prerelease=true for a test release. Existing release tags and assets are not overwritten.
