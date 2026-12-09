import SwiftUI

/// Time, sets and volume of a workout in the feed.
struct FeedWorkoutStats: View {
    let totals: FeedWorkoutTotals

    var body: some View {
        HStack(alignment: .top, spacing: 24) {
            stat("Time", Duration.seconds(Int(totals.duration)).formatted(.units(allowed: [.hours, .minutes, .seconds], width: .narrow, maximumUnitCount: 2)))
            stat("Sets", "\(totals.setCount)")
            stat("Volume", Measurement(value: totals.volumeKg, unit: UnitMass.kilograms).formatted(.measurement(width: .abbreviated, usage: .asProvided, numberFormatStyle: .number.precision(.fractionLength(0)))))
        }
    }

    private func stat(_ label: String, _ value: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            SectionLabel(label)
            Text(value)
                .font(.system(size: 17, weight: .bold))
                .foregroundStyle(AppColor.text)
                .lineLimit(1)
        }
        .accessibilityElement(children: .combine)
    }
}
