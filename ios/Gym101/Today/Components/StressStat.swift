import SwiftUI

/// One number of the day's stress with its name below.
struct StressStat: View {
    let title: String
    /// `nil` without data.
    let score: Int?

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(score.map(String.init) ?? "–")
                .font(.system(size: 28, weight: .bold).monospacedDigit())
                .foregroundStyle(score.map { StressLevel(score: $0).color } ?? AppColor.textMuted)
            Text(title)
                .font(.system(size: 13))
                .foregroundStyle(AppColor.textMuted)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }
}
