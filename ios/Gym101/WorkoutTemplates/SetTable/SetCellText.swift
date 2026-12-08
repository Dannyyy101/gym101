import SwiftUI

/// A value in a set cell, e.g. "12" with the unit "reps" in the muted color, or "–" if empty.
struct SetCellText: View {
    let value: String?
    let unit: String?

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 4) {
            Text(value ?? "–")
                .font(.system(size: 17, weight: .semibold))
                .foregroundStyle(value == nil ? AppColor.textMuted : AppColor.text)
            if let unit, value != nil {
                Text(unit)
                    .font(.system(size: 15))
                    .foregroundStyle(AppColor.textMuted)
            }
        }
        .lineLimit(1)
        .minimumScaleFactor(0.7)
    }
}
