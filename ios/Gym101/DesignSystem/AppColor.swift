import SwiftUI

/// Color palette of the app (theme "Graphite": neutral near-black with white accents).
enum AppColor {
    /// Screen background.
    static let background = Color(hex: 0x0E0E10)
    /// Cards and other raised surfaces.
    static let surface = Color(hex: 0x1E1E21)
    /// Borders, dividers, and tracks of progress rings and bars.
    static let line = Color(hex: 0x303034)
    /// Primary text.
    static let text = Color(hex: 0xFFFFFF)
    /// Secondary text, labels, and inactive icons.
    static let textMuted = Color(hex: 0x8E8E93)
    /// Main accent: progress, rings, primary button, active tab.
    static let accent = Color(hex: 0xFFFFFF)
    /// Secondary accent: second progress series.
    static let accentSecondary = Color(hex: 0x9A9AA0)
    /// Text and icons on top of the accent color.
    static let onAccent = Color(hex: 0x0E0E10)
    /// Destructive actions such as delete. The system red, so it reads as "delete" like everywhere in iOS.
    static let destructive = Color(uiColor: .systemRed)
    /// Recovery levels. The system's traffic-light colors, so high, medium, and low read at a glance.
    static let recoveryHigh = Color(uiColor: .systemGreen)
    static let recoveryMedium = Color(uiColor: .systemYellow)
    static let recoveryLow = Color(uiColor: .systemRed)
    /// Macronutrients. System colors, so the three rings of a day tell apart at a glance.
    static let carbohydrates = Color(uiColor: .systemBlue)
    static let protein = Color(uiColor: .systemGreen)
    static let fat = Color(uiColor: .systemOrange)
}

extension Color {
    /// Creates a color from a hex value, e.g. `Color(hex: 0xFFFFFF)`.
    init(hex: UInt32) {
        self.init(
            red: Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255
        )
    }
}
