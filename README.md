# Real-Time Wages

A native macOS menu bar app skeleton for a lightweight real-time wage calculator.

## Build

```bash
swift build
```

## Test

```bash
swift test
```

## Run During Development

```bash
swift run RealTimeWages
```

When run directly through SwiftPM, the app uses an accessory activation policy. For the packaged no-Dock behavior, build the `.app` bundle.

## Build App Bundle

```bash
./scripts/build-app.sh
open .build/app/RealTimeWages.app
```

The bundle Info.plist sets `LSUIElement` so the app behaves as a menu bar utility.
