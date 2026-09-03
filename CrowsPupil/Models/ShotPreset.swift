import Foundation

/// Reference, not automation - CrowsPupil doesn't fly the drone. This is
/// the shot list you'd otherwise have taped to the back of a phone case,
/// made glanceable instead.
struct ShotPreset: Identifiable, Sendable {
    let id = UUID()
    let name: String
    let move: String
    let note: String
}

extension [ShotPreset] {
    static let documentaryDefaults: [ShotPreset] = [
        ShotPreset(name: "Reveal", move: "Low push-in, rise on approach", note: "Start under eye level, climb through the last third."),
        ShotPreset(name: "Orbit", move: "Slow radius hold on subject", note: "Widest useful radius first pass; tighten on second."),
        ShotPreset(name: "Establishing", move: "High static or slow drift", note: "Let it sit 8-10s before any move — editors need the clean plate."),
        ShotPreset(name: "Follow", move: "Rear 3/4, subject-led speed", note: "Match subject pace, don't lead them."),
        ShotPreset(name: "Departure", move: "Rise and pull back", note: "Reverse of Reveal — good sequence bookend.")
    ]
}
