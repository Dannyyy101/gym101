import Charts
import SwiftUI

/// One bar per day of the last 7 days, today last. Days without a value have no bar.
struct WeekChart: View {
    struct Bar: Identifiable {
        let day: Date
        let value: Double?
        let color: Color

        var id: Date {
            day
        }
    }

    let bars: [Bar]
    /// Top of the value axis, e.g. 21 for strain.
    let maximum: Double

    var body: some View {
        Chart(bars) { bar in
            if let value = bar.value {
                BarMark(x: .value("Day", bar.day, unit: .day), y: .value("Value", value))
                    .foregroundStyle(bar.color)
                    .clipShape(RoundedRectangle(cornerRadius: 4, style: .continuous))
            }
        }
        .chartYScale(domain: 0...maximum)
        .chartXAxis {
            AxisMarks(values: .stride(by: .day)) {
                AxisValueLabel(format: .dateTime.weekday(.narrow), centered: true)
                    .foregroundStyle(AppColor.textMuted)
            }
        }
        .chartYAxis {
            AxisMarks(position: .trailing, values: .automatic(desiredCount: 3)) {
                AxisGridLine().foregroundStyle(AppColor.line)
                AxisValueLabel().foregroundStyle(AppColor.textMuted)
            }
        }
        .frame(height: 140)
    }
}
