import Charts
import SwiftUI

/// One stress value of today with its course over the last 7 days.
struct StressTrendCard: View {
    struct Point: Identifiable {
        let day: Date
        /// `nil` on days without a value.
        let score: Int?

        var id: Date {
            day
        }
    }

    let title: String
    let systemImage: String
    /// Today's value, `nil` without data.
    let score: Int?
    /// The last 7 days, oldest first.
    let points: [Point]

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 8) {
                Label(title, systemImage: systemImage)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(AppColor.textMuted)
                Text(score.map(String.init) ?? "–")
                    .font(.system(size: 32, weight: .bold).monospacedDigit())
                    .foregroundStyle(AppColor.text)
                Text(score.map { StressLevel(score: $0).title } ?? "No data")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(score.map { StressLevel(score: $0).color } ?? AppColor.textMuted)
            }
            Spacer()
            sparkline
                .frame(width: 140, height: 64)
        }
        .card()
        .accessibilityElement(children: .combine)
    }

    private var sparkline: some View {
        Chart(points) { point in
            if let score = point.score {
                LineMark(x: .value("Day", point.day, unit: .day), y: .value("Stress", score))
                    .foregroundStyle(AppColor.accentSecondary)
                    .interpolationMethod(.monotone)
                PointMark(x: .value("Day", point.day, unit: .day), y: .value("Stress", score))
                    .foregroundStyle(StressLevel(score: score).color)
                    .symbolSize(point.id == points.last?.id ? 60 : 16)
            }
        }
        .chartYScale(domain: 0...100)
        .chartXAxis(.hidden)
        .chartYAxis(.hidden)
    }
}
