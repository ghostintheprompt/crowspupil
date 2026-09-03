import XCTest
@testable import CrowsPupil

final class FlightTelemetryTests: XCTestCase {
    func testDisconnectedStateIsFullyZeroed() {
        let d = FlightTelemetry.disconnected
        XCTAssertFalse(d.isConnected)
        XCTAssertEqual(d.batteryPercent, 0)
        XCTAssertEqual(d.signalBars, 0)
        XCTAssertEqual(d.altitudeMeters, 0)
        XCTAssertEqual(d.distanceFromHomeMeters, 0)
        XCTAssertEqual(d.flightTimeSeconds, 0)
        XCTAssertFalse(d.isRecording)
        XCTAssertEqual(d.gpsSatelliteCount, 0)
    }

    func testEquatableDistinguishesRealChanges() {
        var a = FlightTelemetry.disconnected
        var b = FlightTelemetry.disconnected
        XCTAssertEqual(a, b)

        a.batteryPercent = 50
        XCTAssertNotEqual(a, b)

        b.batteryPercent = 50
        XCTAssertEqual(a, b)
    }
}
