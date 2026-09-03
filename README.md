<p align="center">
  <img src="icon.png" width="500" alt="CrowsPupil Icon">
</p>

<p align="center">
  <h1 align="center">CrowsPupil</h1>
  <p align="center"><i>A minimal, sun-readable flight companion. Not another app between you and the shot.</i></p>
</p>

---

## What it is

A production companion for drone documentary and run-and-gun work — built because the manufacturer app is bloated, hard to read outdoors, and built for people shopping in a menu, not people flying and shooting.

CrowsPupil doesn't fly the drone. Your RC does that — it's certified, safety-tested hardware and this isn't trying to replace it. CrowsPupil is the second screen: a glanceable, high-contrast monitor for the numbers that actually matter mid-shoot (battery, signal, altitude, distance, record time), a shot-list reference for repeatable cinematic moves, and a pre-flight checklist. Think the restraint of a Blackmagic camera app, aimed at a drone workflow instead of a cinema camera.

## Why it exists

Built for an active documentary production — travel, outdoor light, no time to dig through a manufacturer app's settings tree mid-take. The three things worth checking at a glance:

1. **Is everything still connected and charged.**
2. **Where am I, and how long have I been recording.**
3. **What's the next move, and did I check the drone before takeoff.**

Everything else is out of scope, on purpose.

## Why it isn'''t just another drone app

The pain point (manufacturer app is bloated, hard to read outdoors) is common knowledge among drone shooters. The architectural answer — build the companion layer well instead of replacing certified flight control — is the same model Blackmagic uses for its own camera apps: don'''t rebuild what already works, make what matters glanceable. That'''s a deliberate product decision, not a shortcut.

The roadmap'''s RF-awareness item exists because this sits at an intersection most drone tools don'''t: built by someone who shoots (knows what a monitor should show mid-take) and does AI-security/RF research (knows what a congested or anomalous signal environment actually means). That combination is what turns "read the telemetry" into "tell me if this location'''s RF environment is going to be a problem before the critical take."

## Architecture

- **SwiftUI, iOS 17+.** Landscape-only — matches how you'd actually hold a phone or tablet mounted to a controller.
- **`TelemetrySource` protocol boundary.** The UI has no idea where telemetry comes from. Today it's `MockTelemetrySource` (plausible, gently-varying values, so the app is fully demoable without a drone in the air). Real DJI SDK integration is a drop-in `DJISDKTelemetrySource` conforming to the same protocol — no UI code changes required when that's wired up.
- **No flight control.** Deliberately. This reads telemetry; your RC keeps flying.

## Roadmap

- [ ] Real DJI SDK integration (`DJISDKTelemetrySource`) — needs a DJI developer account + API key registration. Setup instructions and the real (CocoaPods-based) integration skeleton: [DJI_SDK_SETUP.md](DJI_SDK_SETUP.md).
- [ ] RF environment awareness — passive 2.4GHz signal context (channel occupancy, interference) using the phone's own radio; a hardware SDR path (RTL-SDR/HackRF over USB) is a natural future extension for full-spectrum capture, not required for v1.
- [ ] Editable shot presets (currently a fixed documentary-default list).
- [ ] Persistent pre-flight checklist state across launches.

## Build

```bash
brew install xcodegen   # if you don't have it
xcodegen generate
open CrowsPupil.xcodeproj
```

Requires Xcode 16+, iOS 17 SDK.

---

**GhostInThePrompt.com** // *Not the app you shop in. The app you fly with.*
