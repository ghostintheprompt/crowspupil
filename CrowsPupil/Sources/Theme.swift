import SwiftUI

/// Pro-monitor aesthetic, not a consumer app: pure black, high-contrast
/// numerals, one accent color, nothing decorative. Every value has to be
/// readable at arm's length in direct sun.
enum Theme {
    static let background = Color.black
    static let panel = Color(white: 0.07)
    static let hairline = Color(white: 0.22)
    static let text = Color.white
    static let dim = Color(white: 0.55)
    static let accent = Color(red: 1.0, green: 0.42, blue: 0.15) // signal orange
    static let good = Color(red: 0.35, green: 0.95, blue: 0.55)
    static let warn = Color(red: 1.0, green: 0.78, blue: 0.2)
    static let critical = Color(red: 1.0, green: 0.28, blue: 0.28)
    static let recording = Color(red: 1.0, green: 0.15, blue: 0.15)

    static func numeral(_ size: CGFloat) -> Font {
        .system(size: size, weight: .semibold, design: .monospaced)
    }

    static func label(_ size: CGFloat = 12) -> Font {
        .system(size: size, weight: .medium, design: .monospaced)
    }
}

extension Color {
    /// Battery/signal-style traffic-light coloring, used in a few places.
    static func level(_ fraction: Double) -> Color {
        switch fraction {
        case ..<0.15: return Theme.critical
        case ..<0.35: return Theme.warn
        default: return Theme.good
        }
    }
}
