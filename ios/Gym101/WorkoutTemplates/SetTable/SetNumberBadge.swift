import SwiftUI

/// The number of a set in a circle, at the start of a row of the set table. For a set of an
/// exercise tracked per side, the side ("L" or "R") sits below the number.
struct SetNumberBadge: View {
    let number: Int
    /// `SetSide` API value, `nil` for a set that counts for both sides.
    let side: String?

    var body: some View {
        VStack(spacing: -2) {
            Text("\(number)")
                .font(.system(size: 15, weight: .semibold))
            if let side {
                Text(SetSide.shortName(of: side))
                    .font(.system(size: 10, weight: .bold))
                    .foregroundStyle(AppColor.accent)
            }
        }
        .foregroundStyle(AppColor.text)
        .frame(width: SetTableLayout.numberWidth, height: SetTableLayout.numberWidth)
        .background(AppColor.line, in: Circle())
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(accessibilityText)
    }

    /// "Set 2" or "Set 2, Left".
    private var accessibilityText: String {
        guard let side else { return "Set \(number)" }
        return "Set \(number), \(SetSide.displayName(of: side))"
    }
}
