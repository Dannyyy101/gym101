import Charts
import SwiftUI

/// The stages of a night over time, one row per stage like in Apple Health.
struct SleepTimeline: View {
    let night: Night

    var body: some View {
        Chart(night.segments.filter { SleepStage.shown.contains($0.stage) }, id: \.interval) { segment in
            RectangleMark(
                xStart: .value("Start", segment.interval.start),
                xEnd: .value("End", segment.interval.end),
                y: .value("Stage", segment.stage.name)
            )
            .foregroundStyle(segment.stage.color)
            .clipShape(RoundedRectangle(cornerRadius: 3, style: .continuous))
        }
        .chartYScale(domain: SleepStage.shown.map(\.name))
        .chartXAxis {
            AxisMarks(values: .automatic(desiredCount: 4)) {
                AxisGridLine().foregroundStyle(AppColor.line)
                AxisValueLabel(format: .dateTime.hour().minute()).foregroundStyle(AppColor.textMuted)
            }
        }
        .chartYAxis {
            AxisMarks { AxisValueLabel().foregroundStyle(AppColor.textMuted) }
        }
        .frame(height: 160)
    }
}
