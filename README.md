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

The whole app is a single Swift file plus an `Info.plist` and an icon. To build and launch the app bundle:

```bash
./build.sh
```

The script quits any running instance, assembles `build/MouseInvert.app` from the sources in the repository root (`MouseInvert.swift`, `Info.plist`, `AppIcon.icns`) and opens it. The `build/` directory is a disposable artifact and is not tracked by git.

To build manually without the script:

```bash
mkdir -p build/MouseInvert.app/Contents/MacOS build/MouseInvert.app/Contents/Resources
cp Info.plist build/MouseInvert.app/Contents/Info.plist
cp AppIcon.icns build/MouseInvert.app/Contents/Resources/AppIcon.icns
swiftc -parse-as-library MouseInvert.swift -o build/MouseInvert.app/Contents/MacOS/MouseInvert
```

## Getting Started

After building, double-click `build/MouseInvert.app` to open it. If macOS asks for permission, allow the app under **System Settings → Privacy & Security → Accessibility**. After granting permission, click **Check Access** in the app menu or restart the app.

Click the mouse icon in the menu bar to open the settings:

- **Invert Scroll** — reverses the scroll direction.
- **Smooth Scrolling** — smooths mouse wheel scrolling.
- **Quit** — closes the app.

> **Note:** after overwriting the binary, macOS may revoke the Accessibility permission for security reasons. If scrolling stops working, remove MouseInvert from **System Settings → Privacy & Security → Accessibility** and add it again.

## Limitations

- Accessibility permission is required for event interception.
- The current implementation inverts and smooths discrete mouse wheel events. Continuous scrolling events, such as those from a trackpad, pass through unchanged.
- The app is intended for local use. Code signing and notarization for distribution are not configured in this repository.

## Built With

- Swift and SwiftUI
- CoreGraphics for intercepting and posting scroll events
