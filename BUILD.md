# Build & Test CrowsPupil

### Prerequisites
- macOS with Xcode 16+ (iOS 17 SDK)
- [XcodeGen](https://github.com/yonaskolb/XcodeGen) — `brew install xcodegen`

### Generate the project

The `.xcodeproj` is committed for convenience (clone and open, no extra step),
but it's generated from `project.yml` and should be regenerated after
changing that file or adding/removing source files:

```bash
xcodegen generate
```

### Build

```bash
xcodebuild -project CrowsPupil.xcodeproj -scheme CrowsPupil \
  -destination 'generic/platform=iOS Simulator' build
```

Or open `CrowsPupil.xcodeproj` in Xcode and hit Run.

### Test

```bash
xcrun simctl list devices available   # find a device id
xcodebuild -project CrowsPupil.xcodeproj -scheme CrowsPupil \
  -destination 'id=<device-id>' test
```

6 tests, covering `FlightTelemetry`'s equatable/disconnected-state behavior,
the default checklist/shot-preset data, and — the one worth knowing about —
real async tests against `MockTelemetrySource`'s actual `Timer`-driven update
loop (not a mocked assertion about a mock). Those two tests take a few real
seconds each; that's expected, not a hang.

### Run without a drone

Everything above works with zero hardware. `MockTelemetrySource` produces
plausible, live-updating telemetry so the full app — Monitor, Shots,
Pre-Flight — is demoable end to end without a DJI Neo in the air.
