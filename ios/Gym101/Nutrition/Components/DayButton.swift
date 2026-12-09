import SwiftUI

/// The selected day with a chevron. Opens the calendar.
struct DayButton: View {
    let day: Date
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Text(DayTitle.of(day))
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(AppColor.text)
                Image(systemName: "chevron.down")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(AppColor.textMuted)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Selected day: \(DayTitle.of(day))")
        .accessibilityHint("Opens the calendar")
    }
}
