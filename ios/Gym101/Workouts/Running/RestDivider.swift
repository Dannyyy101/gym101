import SwiftUI

/// A line between two sets with the rest time after the first one in the middle, e.g. "01:30".
struct RestDivider: View {
    let seconds: Int

    var body: some View {
        HStack(spacing: 8) {
            RowDivider()
            Pill(SetValueFormat.duration(seconds))
                .monospacedDigit()
            RowDivider()
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Rest \(SetValueFormat.duration(seconds))")
    }
}
