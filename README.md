# Black Screen (macOS)

A tiny macOS utility that instantly covers all displays with a solid black window and hides the mouse cursor after a few seconds of inactivity. Press any key to exit.

## Features

- All displays: Creates borderless black windows on every connected screen.
- Cursor auto‑hide: Hides the cursor after ~3 seconds of no movement; shows it again when you move the mouse significantly.
- Quick exit: Any key press quits the app.

## Build

Requirements: macOS with Xcode command line tools (for `swiftc`).

```bash
swiftc -O -framework Cocoa main.swift -o black-screen
```

## Run

```bash
./black-screen
```

Notes:
- The app sets its activation policy to accessory (no Dock icon) and raises windows at the screen-saver level.
- Because it only listens to key events while its own windows are frontmost, no Accessibility permissions are required.
- To exit, press any key. If you lose focus somehow, switch apps with Cmd+Tab and re-run/quit as needed.

## Behavior Details

- Windows span each `NSScreen` with `.screenSaver` level and join all Spaces.
- Cursor hides after ~3s of inactivity (restored on movement). The current implementation resets the hide timer only on relatively large pointer movements; small jiggles may not reset it.

## Development

Single-file Swift app using AppKit (`Cocoa`). No project file or SwiftPM manifest is required.

## License

Add your preferred license here before publishing.

