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
                yStart: .value("Row start", Self.row(of: segment.stage) + 0.1),
                yEnd: .value("Row end", Self.row(of: segment.stage) + 0.9)
            )
            .foregroundStyle(segment.stage.color)
            .clipShape(RoundedRectangle(cornerRadius: 3, style: .continuous))
        }
        .chartYScale(domain: 0...Double(SleepStage.shown.count))
        .chartXAxis {
            AxisMarks(values: .automatic(desiredCount: 4)) {
                AxisGridLine().foregroundStyle(AppColor.line)
                AxisValueLabel(format: .dateTime.hour().minute()).foregroundStyle(AppColor.textMuted)
            }
        }
        .chartYAxis {
            AxisMarks(values: SleepStage.shown.map { Self.row(of: $0) + 0.5 }) { value in
                AxisValueLabel {
                    if let center = value.as(Double.self), let stage = Self.stage(atRowCenter: center) {
                        Text(stage.name).foregroundStyle(AppColor.textMuted)
                    }
                }
            }
        }
        .frame(height: 160)
    }

    /// Row of a stage counted from the bottom, so the first shown stage is the top row.
    private static func row(of stage: SleepStage) -> Double {
        Double(SleepStage.shown.count - 1 - (SleepStage.shown.firstIndex(of: stage) ?? 0))
    }

    private static func stage(atRowCenter center: Double) -> SleepStage? {
        SleepStage.shown.first { row(of: $0) + 0.5 == center }
    }
}
