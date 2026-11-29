# crows_pupil

A minimal, sun-readable drone-production companion app, native SwiftUI/iOS. Built after Michael's own DuckHunter security audit turned into "I need this for my actual documentary shoot" — not a security research tool, a production tool. Design reference he gave directly: "the Blackmagic app for drones" — high-contrast, glanceable, no menu-diving, monitoring not flight control (his physical DJI RC keeps flying the aircraft; this reads telemetry and gets out of the way).

Moved here 2026-10-11 from the shared root `GEMINI.md` (formerly `CLAUDE.md`).

## Current state

- Scaffolded with XcodeGen (`project.yml` -> `xcodegen generate` -> `.xcodeproj`, committed so anyone cloning can open it directly without installing XcodeGen first).
- `TelemetrySource` protocol boundary: `MockTelemetrySource` today (plausible live-updating values), and `DJISDKTelemetrySource` is the drop-in path once Michael registers a DJI developer account/API key.
- Three screens: Monitor (telemetry), Shots (cinematic move reference list), Pre-Flight (checklist). No flight control anywhere, deliberately.
- **Verified for real, not just compiled (2026-09-03):** built via `xcodebuild` for iOS Simulator, installed, launched, confirmed live-updating telemetry (battery draining, flight timer and REC timecode ticking) via `simctl` + screenshots.
- Git initialized, remote wired to `https://github.com/ghostintheprompt/crowspupil.git`.
- Real RF reconnaissance (`system_profiler SPAirPortDataType -json`) was confirmed to give real channel/PHY/security/signal data without sudo (SSID/BSSID redacted unless Location Services permission is granted). Valid optional roadmap path if ambient RF awareness is folded into CrowsPupil later.
- [x] Brought to bench standard (2026-09-03): real test target (6 tests passing, including async tests against the Timer-driven mock), Monitor HUD design pass (battery fill bar, corner-bracket framing, low-battery pulse), `BUILD.md`, and README differentiation story.
- [ ] DJI SDK integration — architecture written in `DJI_SDK_SETUP.md` (CocoaPods, `DJISDKManager` registration flow, `DJISDKTelemetrySource` skeleton); blocked only on DJI Developer registration + API key so `DJIFlightControllerState` properties marked `// VERIFY` can be verified against live SDK headers.
- [ ] Decide whether/how to fold in RF environment awareness (software-only via phone WiFi, or via RTL-SDR/HackRF — `duck_hunter`'s `HardwareBridge.tsx` already has real WebUSB VID/PID code for that hardware; see `~/Documents/CYBER_BENCH.md`).
