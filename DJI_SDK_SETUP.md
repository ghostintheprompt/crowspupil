# Wiring in the real DJI SDK

This is the one piece of CrowsPupil I can't build and verify myself the way
I did everything else — DJI's SDK sits behind their own developer
registration and approval, and I don't have access to install or test it.
Everything below is accurate to DJI's publicly documented integration
pattern (verified against `developer.dji.com` and the `dji-sdk/Mobile-SDK-iOS`
repo), but the exact property names for reading telemetry off a connected
aircraft are marked `// VERIFY` in the code rather than asserted as fact —
DJI's full API reference isn't something I could pull with confidence, and
guessing specific field names here would be worse than leaving them for you
to confirm once you actually have SDK access to test against.

## 1. DJI Developer Account + App Key

1. Register at [developer.dji.com](https://developer.dji.com) (this step is yours — I can't create accounts).
2. Create a new app in their console.
3. **Bundle ID must exactly match** `com.ghostintheprompt.crowspupil` (see `project.yml`) — DJI ties the App Key to a specific bundle identifier, and a mismatch is the #1 cause of SDK registration silently failing.
4. Copy the generated App Key.

## 2. Install the SDK (CocoaPods — DJI does not currently support Swift Package Manager)

```bash
sudo gem install cocoapods   # if you don't have it
pod init                      # if there's no Podfile yet
```

Add to the generated `Podfile`:

```ruby
platform :ios, '17.0'

target 'CrowsPupil' do
  use_frameworks!
  pod 'DJI-SDK-iOS', '~> 4.16'
end
```

```bash
pod install
```

**From here on, open `CrowsPupil.xcworkspace`, not `.xcodeproj`** — CocoaPods generates a workspace that wraps your project plus the pod; opening the plain `.xcodeproj` after this step will fail to find the DJI frameworks.

## 3. Add the App Key to Info.plist

Add this key to `CrowsPupil/Info.plist` (or via `project.yml`'s `info.properties` block, matching how `UILaunchScreen` etc. are already set there):

```xml
<key>DJISDKAppKey</key>
<string>YOUR_APP_KEY_HERE</string>
```

Don't commit the real key. Once you have one, either keep it out of git (add an entry to `.gitignore` for a local override file) or use an Xcode build setting injected at build time — happy to wire that up once you're at this step for real.

## 4. Registration flow

DJI's SDK requires an explicit registration call before anything else works — this pattern (`DJISDKManager.registerApp`) is the one part of the integration I'm confident is accurate, since it's been the stable entry point across DJI's SDK history:

```swift
import DJISDK

final class DJISDKRegistration: NSObject, DJISDKManagerDelegate {
    static let shared = DJISDKRegistration()

    func register() {
        DJISDKManager.registerApp(with: self)
    }

    func appRegisteredWithError(_ error: Error?) {
        if let error {
            print("DJI SDK registration failed: \(error.localizedDescription)")
            return
        }
        print("DJI SDK registered — starting connection to product.")
        DJISDKManager.startConnectionToProduct()
    }

    // VERIFY: exact delegate method signatures against the version of
    // DJI-SDK-iOS actually installed - these can shift between minor
    // versions and I can't confirm the current signature without the
    // pod installed.
    func productConnected(_ product: DJIBaseProduct?) {
        print("Product connected: \(product?.model ?? "unknown")")
    }

    func productDisconnected() {
        print("Product disconnected.")
    }
}
```

## 5. The telemetry source (drop-in, matches the existing protocol boundary)

This is the piece that plugs into what's already built — `TelemetrySource`
doesn't change, `RootView` just swaps `MockTelemetrySource()` for
`DJISDKTelemetrySource()` once this is real. Skeleton below; the
`// VERIFY` lines are exactly where you'll need to check against DJI's
actual API reference (or just build it — the compiler will tell you the
real property names the moment Xcode can see the DJI frameworks, which it
can't right now since the pod isn't installed in this repo).

```swift
import DJISDK

final class DJISDKTelemetrySource: TelemetrySource, @unchecked Sendable {
    private var flightControllerDelegate: FlightControllerDelegateBridge?

    func start(onUpdate: @escaping @Sendable (FlightTelemetry) -> Void) {
        guard let aircraft = DJISDKManager.product() as? DJIAircraft,
              let flightController = aircraft.flightController else {
            onUpdate(.disconnected)
            return
        }

        let bridge = FlightControllerDelegateBridge(onUpdate: onUpdate)
        flightController.delegate = bridge
        self.flightControllerDelegate = bridge

        // VERIFY: DJIBattery's delegate/state API for battery percentage -
        // likely aircraft.battery?.delegate = ... with a didUpdate(state:)
        // callback exposing something like state.batteryEnergyRemainingPercent,
        // but confirm the exact property name once the pod is installed.

        // VERIFY: DJIRemoteController for signal bars - likely
        // aircraft.remoteController?.delegate with an RC signal quality field.
    }

    func stop() {
        flightControllerDelegate = nil
    }
}

private final class FlightControllerDelegateBridge: NSObject, DJIFlightControllerDelegate {
    let onUpdate: @Sendable (FlightTelemetry) -> Void

    init(onUpdate: @escaping @Sendable (FlightTelemetry) -> Void) {
        self.onUpdate = onUpdate
    }

    // VERIFY: exact method name and DJIFlightControllerState property names.
    // The mapping below shows the *shape* (state object -> FlightTelemetry),
    // not confirmed property names.
    func flightController(_ fc: DJIFlightController, didUpdate state: DJIFlightControllerState) {
        let telemetry = FlightTelemetry(
            batteryPercent: 0,          // VERIFY: from DJIBatteryState, not flight controller state
            signalBars: 0,               // VERIFY: from DJIRCInformation / signal quality
            altitudeMeters: 0,           // VERIFY: state.altitude or similar
            distanceFromHomeMeters: 0,   // VERIFY: state.distance or computed from GPS coords
            flightTimeSeconds: 0,        // VERIFY: often tracked separately, not on FC state
            isRecording: false,          // VERIFY: from camera state, not flight controller
            recordTimecodeSeconds: 0,
            gpsSatelliteCount: 0,        // VERIFY: state.satelliteCount or similar
            isConnected: true
        )
        onUpdate(telemetry)
    }
}
```

## What to do when you're actually at this step

Install the pod, open the workspace, and try to build. Xcode's autocomplete
on `DJIFlightControllerState.` will show you the real property list — at
that point, replace every `// VERIFY` placeholder with the confirmed real
value and delete this note. That's a fast pass once the SDK is actually
in front of you; it's not fast to fake from outside it.
