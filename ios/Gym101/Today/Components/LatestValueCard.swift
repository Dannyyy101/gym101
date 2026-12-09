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
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(AppColor.textMuted)
            HStack(alignment: .firstTextBaseline, spacing: 4) {
                Text(value)
                    .font(.system(size: 28, weight: .bold).monospacedDigit())
                    .foregroundStyle(AppColor.text)
                Text(unit)
                    .font(.system(size: 15, weight: .medium))
                    .foregroundStyle(AppColor.textMuted)
            }
            Text(updatedAt.map { "Updated: \(TimeFormat.time($0))" } ?? "No data")
                .font(.system(size: 12))
                .foregroundStyle(AppColor.textMuted)
        }
        .card()
    }
}
