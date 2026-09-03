import Foundation

/// A single snapshot of everything worth glancing at mid-flight.
/// Deliberately flat and small - this is a monitor, not a flight log.
struct FlightTelemetry: Sendable, Equatable {
    var batteryPercent: Int
    var signalBars: Int          // 0...4, matches the RC's own signal readout
    var altitudeMeters: Double
    var distanceFromHomeMeters: Double
    var flightTimeSeconds: Int
    var isRecording: Bool
    var recordTimecodeSeconds: Int
    var gpsSatelliteCount: Int
    var isConnected: Bool

    static let disconnected = FlightTelemetry(
        batteryPercent: 0,
        signalBars: 0,
        altitudeMeters: 0,
        distanceFromHomeMeters: 0,
        flightTimeSeconds: 0,
        isRecording: false,
        recordTimecodeSeconds: 0,
        gpsSatelliteCount: 0,
        isConnected: false
    )
}

/// The seam real DJI SDK integration slots into later. Nothing above this
/// protocol needs to know or care where telemetry actually comes from -
/// swap MockTelemetrySource for a DJISDKTelemetrySource and every view
/// keeps working unchanged. That's the whole point of the boundary.
protocol TelemetrySource: Sendable {
    func start(onUpdate: @escaping @Sendable (FlightTelemetry) -> Void)
    func stop()
}

/// Stands in until DJI SDK integration is wired up (needs a DJI developer
/// account + API key registration on Michael's end - see README). Produces
/// plausible, gently-varying values so the UI can be built and demoed
/// today without a drone in the air.
final class MockTelemetrySource: TelemetrySource, @unchecked Sendable {
    private var timer: Timer?
    private var elapsed = 0
    private var battery = 92

    func start(onUpdate: @escaping @Sendable (FlightTelemetry) -> Void) {
        onUpdate(FlightTelemetry(
            batteryPercent: battery,
            signalBars: 4,
            altitudeMeters: 0,
            distanceFromHomeMeters: 0,
            flightTimeSeconds: 0,
            isRecording: false,
            recordTimecodeSeconds: 0,
            gpsSatelliteCount: 14,
            isConnected: true
        ))

        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            guard let self else { return }
            self.elapsed += 1
            if self.elapsed % 12 == 0, self.battery > 8 {
                self.battery -= 1
            }
            let altitude = 18 + 6 * sin(Double(self.elapsed) / 14)
            let distance = 40 + 30 * sin(Double(self.elapsed) / 22)

            onUpdate(FlightTelemetry(
                batteryPercent: self.battery,
                signalBars: self.elapsed % 47 == 0 ? 3 : 4,
                altitudeMeters: max(0, altitude),
                distanceFromHomeMeters: max(0, distance),
                flightTimeSeconds: self.elapsed,
                isRecording: true,
                recordTimecodeSeconds: self.elapsed,
                gpsSatelliteCount: 13 + Int.random(in: 0...2),
                isConnected: true
            ))
        }
    }

    func stop() {
        timer?.invalidate()
        timer = nil
    }
}
