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
- Accessibility permission, required to intercept and post scroll events.

## Getting Started

Double-click `MouseInvert.app` to open it. If macOS asks for permission, allow the app under **System Settings → Privacy & Security → Accessibility**. After granting permission, click **Check Access** in the app menu or restart the app.

Click the mouse icon in the menu bar to open the settings:

- **Invert Scroll** — reverses the scroll direction.
- **Smooth Scrolling** — smooths mouse wheel scrolling.
- **Quit** — closes the app.

## Building from Source

The source code is in `MouseInvert.swift`. This repository does not currently include an Xcode project or build script. To build the app, open Xcode on macOS, create a **macOS App** project using SwiftUI, replace the generated app source file with the contents of `MouseInvert.swift`, and build the project. The minimum supported macOS version is 13.

## Limitations

- Accessibility permission is required for event interception.
- The current implementation inverts and smooths discrete mouse wheel events. Continuous scrolling events, such as those from a trackpad, pass through unchanged.
- The app is intended for local use. Code signing and notarization for distribution are not configured in this repository.

## Built With

- Swift and SwiftUI
- CoreGraphics for intercepting and posting scroll events
