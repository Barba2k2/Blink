# Blink

Internet monitor for the macOS menu bar, with an iPhone companion. Native Swift and SwiftUI.

## Layout

- `Packages/BlinkCore`: detection, history, reliability, diagnostics, speed test, device scan, signal channel. Tests live in `Tests/BlinkCoreTests`.
- `Apps/BlinkMac`: menu bar app.
- `Apps/BlinkPhone`: iPhone app that shows what the Mac reports.
- `project.yml`: XcodeGen spec. The `.xcodeproj` is generated and ignored.
- `docs/provisional-defaults.md`: values the PRD leaves open.

## Build

```bash
xcodegen generate
```

```bash
cd Packages/BlinkCore && swift test
```

```bash
swiftlint lint --quiet
```

## Notes

- The iPhone and Mac pair with an 8-digit code. Messages are sealed with a key derived from it, so pair on a trusted network.
- The device list finds hosts by TCP probes and Bonjour. Hosts that ignore every connection do not appear.
