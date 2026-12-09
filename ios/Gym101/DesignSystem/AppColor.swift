import SwiftUI

/// Color palette of the app (theme "Glut": warm dark with orange and amber).
enum AppColor {
    /// Screen background.
    static let background = Color(hex: 0x141113)
    /// Cards and other raised surfaces.
    static let surface = Color(hex: 0x211C1F)
    /// Borders, dividers, and tracks of progress rings and bars.
    static let line = Color(hex: 0x332B30)
    /// Primary text.
    static let text = Color(hex: 0xF7F1EE)
    /// Secondary text, labels, and inactive icons.
    static let textMuted = Color(hex: 0xA8999F)
    /// Main accent: progress, rings, primary button, active tab.
    static let accent = Color(hex: 0xFF6A3D)
    /// Secondary accent: second progress series.
    static let accentSecondary = Color(hex: 0xFFB547)
    /// Text and icons on top of the accent color.
    static let onAccent = Color(hex: 0x141113)
    /// Destructive actions such as delete. The system red, so it reads as "delete" like everywhere in iOS.
    static let destructive = Color(uiColor: .systemRed)
    /// Recovery levels. The system's traffic-light colors, so high, medium, and low read at a glance.
    static let recoveryHigh = Color(uiColor: .systemGreen)
    static let recoveryMedium = Color(uiColor: .systemYellow)
    static let recoveryLow = Color(uiColor: .systemRed)
}

extension Color {
    /// Creates a color from a hex value, e.g. `Color(hex: 0xFF6A3D)`.
    init(hex: UInt32) {
        self.init(
            red: Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255
        )
    }
}
