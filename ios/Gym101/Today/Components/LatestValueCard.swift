import SwiftUI

/// The latest reading of a health value with the time it was recorded.
struct LatestValueCard: View {
    let title: String
    let systemImage: String
    let value: String
    let unit: String
    let updatedAt: Date?

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label(title, systemImage: systemImage)
                .font(AppFont.subheadlineStrong)
                .foregroundStyle(AppColor.textMuted)
            HStack(alignment: .firstTextBaseline, spacing: 4) {
                Text(value)
                    .font(AppFont.displayLarge.monospacedDigit())
                    .foregroundStyle(AppColor.text)
                Text(unit)
                    .font(AppFont.bodyStrong)
                    .foregroundStyle(AppColor.textMuted)
            }
            Text(updatedAt.map { "Updated: \(TimeFormat.time($0))" } ?? "No data")
                .font(AppFont.caption)
                .foregroundStyle(AppColor.textMuted)
        }
        .card()
    }
}
