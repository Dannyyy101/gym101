import SwiftUI
import UIKit

/// Type scale of the app (decision 0060). Views take every font from here and never use literal
/// sizes. Numbers and titles use Inter Display ExtraBold, the typeface of the app icon; running text
/// and SF Symbols use the system font.
enum AppFont {
    /// PostScript name of the bundled font (`Fonts/InterDisplay-ExtraBold.ttf`, listed under
    /// `UIAppFonts` in the Info.plist).
    static let displayFontName = "InterDisplay-ExtraBold"

    // MARK: Display (Inter Display ExtraBold)

    /// The one main number of a page, e.g. the score in a score header or the workout timer.
    static let hero = display(56)
    /// Large values and screen titles.
    static let displayLarge = display(36)
    /// Values on cards and section titles.
    static let displayMedium = display(26)
    /// Small values and card titles.
    static let displaySmall = display(20)

    // MARK: Text (system font)

    /// Row titles and emphasized labels.
    static let headline = Font.system(size: 17, weight: .semibold)
    /// Running text.
    static let body = Font.system(size: 15)
    /// Emphasized running text and button labels.
    static let bodyStrong = Font.system(size: 15, weight: .semibold)
    /// Secondary lines under a title.
    static let subheadline = Font.system(size: 13)
    /// Emphasized secondary lines and small labels.
    static let subheadlineStrong = Font.system(size: 13, weight: .semibold)
    /// Small notes, units, and times.
    static let caption = Font.system(size: 12)
    /// Emphasized small notes.
    static let captionStrong = Font.system(size: 12, weight: .semibold)
    /// The smallest text, e.g. axis labels.
    static let caption2 = Font.system(size: 11)
    /// The smallest emphasized text, e.g. section labels and tab names.
    static let caption2Strong = Font.system(size: 11, weight: .semibold)

    // MARK: Icons (SF Symbols)

    /// Icons inside small round buttons.
    static let iconSmall = Font.system(size: 15, weight: .semibold)
    /// Toolbar and action icons.
    static let icon = Font.system(size: 17, weight: .semibold)
    /// Icons that lead a row or a field.
    static let iconMedium = Font.system(size: 20, weight: .semibold)
    /// Icons that lead a card or a page header.
    static let iconLarge = Font.system(size: 28, weight: .semibold)
    /// The single large symbol of a screen, e.g. the check mark of a finished workout.
    static let iconHero = Font.system(size: 64)

    /// Inter Display ExtraBold at a fixed size, like the system sizes of the rest of the app.
    static func display(_ size: CGFloat) -> Font {
        .custom(displayFontName, fixedSize: size)
    }

    /// Inter Display ExtraBold as a `UIFont`, for UIKit appearances such as the navigation bar.
    static func uiDisplay(_ size: CGFloat) -> UIFont {
        UIFont(name: displayFontName, size: size) ?? .systemFont(ofSize: size, weight: .heavy)
    }
}
