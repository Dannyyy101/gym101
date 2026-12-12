import Charts
import SwiftUI

/// The progress of an exercise as a line over time, with a dot per workout.
struct ProgressChart: View {
    let points: [ProgressPoint]
    /// The time the horizontal axis spans.
    let interval: DateInterval

    var body: some View {
        Chart(points) { point in
            LineMark(x: .value("Date", point.date), y: .value("Value", point.value))
                .foregroundStyle(AppColor.accent)
            PointMark(x: .value("Date", point.date), y: .value("Value", point.value))
                .foregroundStyle(AppColor.accent)
        }
        .chartXScale(domain: interval.start...interval.end)
        .chartYScale(domain: .automatic(includesZero: false))
        .chartXAxis {
            AxisMarks(values: .automatic(desiredCount: 4)) {
                AxisValueLabel()
                    .foregroundStyle(AppColor.textMuted)
            }
        }
        .chartYAxis {
            AxisMarks(position: .trailing) {
                AxisGridLine().foregroundStyle(AppColor.line)
                AxisValueLabel().foregroundStyle(AppColor.textMuted)
            }
        }
        .frame(height: 220)
    }
}
