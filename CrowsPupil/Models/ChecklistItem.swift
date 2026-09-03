import Foundation

struct ChecklistItem: Identifiable, Sendable {
    let id = UUID()
    let text: String
    var isDone: Bool = false
}

extension [ChecklistItem] {
    static let preflightDefaults: [ChecklistItem] = [
        ChecklistItem(text: "Batteries charged — drone + controller"),
        ChecklistItem(text: "Props checked for cracks/damage"),
        ChecklistItem(text: "Storage card has space for today's shoot"),
        ChecklistItem(text: "Firmware up to date"),
        ChecklistItem(text: "Airspace/permit cleared for this location"),
        ChecklistItem(text: "Home point set, GPS lock confirmed"),
        ChecklistItem(text: "Gimbal calibrated, lens clean"),
        ChecklistItem(text: "Return-to-home altitude set above obstacles")
    ]
}
