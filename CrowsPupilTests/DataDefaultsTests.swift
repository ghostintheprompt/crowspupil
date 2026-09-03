import XCTest
@testable import CrowsPupil

final class DataDefaultsTests: XCTestCase {
    func testPreflightDefaultsAreNonEmptyAndStartUnchecked() {
        let items: [ChecklistItem] = .preflightDefaults
        XCTAssertFalse(items.isEmpty)
        XCTAssertTrue(items.allSatisfy { !$0.isDone })
        XCTAssertTrue(items.allSatisfy { !$0.text.isEmpty })

        // Every item needs a stable identity for SwiftUI's List/ForEach diffing.
        let ids = Set(items.map(\.id))
        XCTAssertEqual(ids.count, items.count, "duplicate ChecklistItem ids would break List diffing")
    }

    func testDocumentaryShotPresetsAreNonEmptyAndDistinct() {
        let presets: [ShotPreset] = .documentaryDefaults
        XCTAssertFalse(presets.isEmpty)

        let names = presets.map(\.name)
        XCTAssertEqual(Set(names).count, names.count, "duplicate shot preset names would confuse the reference list")

        for preset in presets {
            XCTAssertFalse(preset.move.isEmpty)
            XCTAssertFalse(preset.note.isEmpty)
        }
    }
}
