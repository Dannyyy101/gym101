import Charts
import SwiftUI

/// The day's stress readings over 24 hours, in the color of their level. The time asleep is
/// shaded.
struct StressDayChart: View {
    let readings: [StressReading]
    /// The night that ended on the day, `nil` without sleep data.
    let sleep: DateInterval?
    /// Start of the day.
    let day: Date

    private var dayInterval: DateInterval {
        DateInterval(start: day, duration: 24 * 60 * 60)
    }

    private struct Segment: Identifiable {
        let id: Date
        let from: StressReading
        let to: StressReading
    }

    /// The lines between neighboring readings, each in the color of its end. Gaps stay open.
    private var segments: [Segment] {
        zip(readings, readings.dropFirst())
            .filter { $1.date.timeIntervalSince($0.date) <= StressCalculator.maximumHold }
            .map { Segment(id: $1.date, from: $0, to: $1) }
    }

    var body: some View {
        Chart {
            if let sleep, let shown = sleep.intersection(with: dayInterval) {
                RectangleMark(
                    xStart: .value("Start", shown.start), xEnd: .value("End", shown.end),
                    yStart: .value("Min", 0), yEnd: .value("Max", 100)
                )
                .foregroundStyle(AppColor.line.opacity(0.6))
            }
            ForEach(segments) { segment in
                ForEach([segment.from, segment.to]) { reading in
                    LineMark(
                        x: .value("Time", reading.date), y: .value("Stress", reading.score),
                        series: .value("Segment", segment.id)
                    )
                    .foregroundStyle(segment.to.level.color)
                }
            }
            if let last = readings.last {
                PointMark(x: .value("Time", last.date), y: .value("Stress", last.score))
                    .foregroundStyle(last.level.color)
                    .symbolSize(70)
            }
        }
        .chartXScale(domain: dayInterval.start...dayInterval.end)
        .chartYScale(domain: 0...100)
        .chartXAxis {
            AxisMarks(values: .stride(by: .hour, count: 6)) {
                AxisValueLabel(format: .dateTime.hour(.twoDigits(amPM: .omitted)).minute())
                    .foregroundStyle(AppColor.textMuted)
            }
        }
        .chartYAxis {
            AxisMarks(position: .trailing, values: [0, 25, 50, 75, 100]) {
                AxisGridLine().foregroundStyle(AppColor.line)
                AxisValueLabel().foregroundStyle(AppColor.textMuted)
            }
        }
        .frame(height: 220)
    }
}
