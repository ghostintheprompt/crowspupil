import XCTest
@testable import CrowsPupil

final class MockTelemetrySourceTests: XCTestCase {
    /// Real async behavior, not a mocked assertion about a mock - the point
    /// of this test is to prove the Timer-driven update loop actually runs
    /// and produces sane, evolving values over real wall-clock time.
    func testStartDeliversInitialReadingThenEvolvesOverTime() {
        let source = MockTelemetrySource()
        nonisolated(unsafe) var readings: [FlightTelemetry] = []
        let gotThreeReadings = expectation(description: "at least 3 telemetry updates")

        source.start { reading in
            readings.append(reading)
            if readings.count == 3 {
                gotThreeReadings.fulfill()
            }
        }

        wait(for: [gotThreeReadings], timeout: 5.0)
        source.stop()

        XCTAssertEqual(readings.count, 3)

        // First reading: connected, not yet recording, zeroed flight state.
        let first = readings[0]
        XCTAssertTrue(first.isConnected)
        XCTAssertFalse(first.isRecording)
        XCTAssertEqual(first.flightTimeSeconds, 0)
        XCTAssertGreaterThan(first.batteryPercent, 0)

        // Subsequent readings: recording started, flight time actually
        // advances (proves the Timer callback is real, not a no-op).
        let second = readings[1]
        XCTAssertTrue(second.isRecording)
        XCTAssertGreaterThan(second.flightTimeSeconds, first.flightTimeSeconds)

        let third = readings[2]
        XCTAssertGreaterThan(third.flightTimeSeconds, second.flightTimeSeconds)

        // Battery never increases.
        XCTAssertLessThanOrEqual(third.batteryPercent, second.batteryPercent)
        XCTAssertLessThanOrEqual(second.batteryPercent, first.batteryPercent)

        // Altitude/distance stay non-negative (the sine-wave model is clamped).
        XCTAssertGreaterThanOrEqual(third.altitudeMeters, 0)
        XCTAssertGreaterThanOrEqual(third.distanceFromHomeMeters, 0)
    }

    func testStopPreventsFurtherUpdates() {
        let source = MockTelemetrySource()
        nonisolated(unsafe) var updateCount = 0
        let gotFirstUpdate = expectation(description: "first update")

        source.start { _ in
            updateCount += 1
            if updateCount == 1 {
                gotFirstUpdate.fulfill()
            }
        }

        wait(for: [gotFirstUpdate], timeout: 2.0)
        source.stop()

        let countAtStop = updateCount
        // Give the invalidated timer a window where it would have fired
        // again if stop() hadn't actually invalidated it.
        let noMoreUpdates = expectation(description: "no updates after stop")
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            noMoreUpdates.fulfill()
        }
        wait(for: [noMoreUpdates], timeout: 3.0)

        XCTAssertEqual(updateCount, countAtStop, "stop() should invalidate the timer, not just stop future callers from listening")
    }
}
