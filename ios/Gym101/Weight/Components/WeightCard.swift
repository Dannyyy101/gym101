import SwiftUI

/// The newest body weight with the day it was recorded.
struct WeightCard: View {
    let latest: WeightEntry?

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label("Weight", systemImage: "scalemass.fill")
                .font(AppFont.subheadlineStrong)
                .foregroundStyle(AppColor.textMuted)
            HStack(alignment: .firstTextBaseline, spacing: 4) {
                Text(latest.map { WeightFormat.kilograms($0.kilograms) } ?? "–")
                    .font(AppFont.displaySmall.monospacedDigit())
                    .foregroundStyle(AppColor.text)
                if latest != nil {
                    Text("kg")
                        .font(AppFont.subheadlineStrong)
                        .foregroundStyle(AppColor.textMuted)
                }
            }
            Text(latest.map { WeightFormat.day($0.date) } ?? "No data")
                .font(AppFont.caption)
                .foregroundStyle(AppColor.textMuted)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .card()
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(accessibilityText)
    }

    private var accessibilityText: String {
        guard let latest else { return "Weight: no data" }
        return "Weight: \(WeightFormat.kilograms(latest.kilograms)) kg, \(WeightFormat.day(latest.date))"
    }
}
