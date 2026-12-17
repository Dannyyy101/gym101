import SwiftUI

extension BiologicalAge {
    /// An age or a difference in years with one decimal, e.g. "24.3".
    static func text(for years: Double) -> String {
        years.formatted(.number.precision(.fractionLength(1)))
    }

    /// The gap in words, e.g. "2.3 years younger".
    var gapText: String {
        let difference = Self.text(for: abs(gap))
        guard difference != Self.text(for: 0) else { return "Same as your age" }
        return "\(difference) years \(gap < 0 ? "younger" : "older")"
    }

    var color: Color {
        gap <= 0 ? AppColor.recoveryHigh : AppColor.recoveryMedium
    }
}
