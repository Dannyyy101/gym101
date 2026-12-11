import SwiftUI
import UIKit

/// Color palette of the app (theme "Graphite"). Every color has a light and a dark value; the app
/// follows the system appearance (decisions 0040 and 0053).
enum AppColor {
    /// Screen background.
    static let background = Color(light: 0xFFFFFF, dark: 0x0E0E10)
    /// Cards and other raised surfaces.
    static let surface = Color(light: 0xF4F4F5, dark: 0x1E1E21)
    /// Borders, dividers, and tracks of progress rings and bars.
    static let line = Color(light: 0xE4E4E7, dark: 0x303034)
    /// Primary text.
    static let text = Color(light: 0x0E0E10, dark: 0xFFFFFF)
    /// Secondary text, labels, and inactive icons.
    static let textMuted = Color(light: 0x6E6E73, dark: 0x8E8E93)
    /// Main accent: progress, rings, primary button, active tab.
    static let accent = Color(light: 0x0E0E10, dark: 0xFFFFFF)
    /// Secondary accent: second progress series.
    static let accentSecondary = Color(light: 0x9A9AA0, dark: 0x9A9AA0)
    /// Text and icons on top of the accent color.
    static let onAccent = Color(light: 0xFFFFFF, dark: 0x0E0E10)
    /// Destructive actions such as delete. The system red, so it reads as "delete" like everywhere in iOS.
    static let destructive = Color(uiColor: .systemRed)
    /// Checked-off sets and finished exercises of the running workout. The system green.
    static let completed = Color(uiColor: .systemGreen)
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
        self.init(uiColor: UIColor(hex: hex))
    }

    /// A color that uses `light` in light mode and `dark` in dark mode.
    init(light: UInt32, dark: UInt32) {
        self.init(uiColor: UIColor { traits in
            UIColor(hex: traits.userInterfaceStyle == .dark ? dark : light)
        })
    }
}

extension UIColor {
    /// Creates a color from a hex value, e.g. `UIColor(hex: 0xFFFFFF)`.
    convenience init(hex: UInt32) {
        self.init(
            red: CGFloat((hex >> 16) & 0xFF) / 255,
            green: CGFloat((hex >> 8) & 0xFF) / 255,
            blue: CGFloat(hex & 0xFF) / 255,
            alpha: 1
        )
    }
}
