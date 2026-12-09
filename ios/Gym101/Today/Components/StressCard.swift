import SwiftUI

/// Today's stress: the latest reading as a gauge, with the highest, lowest, and average.
struct StressCard: View {
    let stress: Stress?

    var body: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 14) {
                header
                HStack(spacing: 0) {
                    StressStat(title: "Highest", score: stress?.highest)
                    StressStat(title: "Lowest", score: stress?.lowest)
                    StressStat(title: "Average", score: stress?.average)
                }
            }
            StressGauge(score: stress?.current, levelTitle: stress?.level.title ?? "No data")
        }
        .card()
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("Today's Stress")
                .font(.system(size: 17, weight: .semibold))
                .foregroundStyle(AppColor.text)
            Text(stress.map { "Last updated at \(TimeFormat.time($0.updatedAt))" } ?? "No data yet")
                .font(.system(size: 12))
                .foregroundStyle(AppColor.textMuted)
        }
    }
}
