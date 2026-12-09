import SwiftUI

/// Minutes in each heart rate zone of a day, hardest zone first, as bars relative to the zone
/// with the most minutes.
struct HeartRateZoneBars: View {
    let zoneMinutes: [HeartRateZone: Double]

    var body: some View {
        VStack(spacing: 10) {
            ForEach(HeartRateZone.allCases.reversed(), id: \.self) { zone in
                row(zone, minutes: zoneMinutes[zone] ?? 0)
            }
        }
    }

    private var mostMinutes: Double {
        max(zoneMinutes.values.max() ?? 0, 1)
    }

    private func row(_ zone: HeartRateZone, minutes: Double) -> some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 1) {
                Text(zone.name)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(AppColor.text)
                Text(zone.range)
                    .font(.system(size: 11))
                    .foregroundStyle(AppColor.textMuted)
            }
            .frame(width: 70, alignment: .leading)
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    Capsule().fill(AppColor.line)
                    Capsule()
                        .fill(zone.color)
                        .frame(width: geometry.size.width * minutes / mostMinutes)
                }
            }
            .frame(height: 8)
            Text(TimeFormat.words(minutes * 60))
                .font(.system(size: 14, weight: .medium).monospacedDigit())
                .foregroundStyle(AppColor.text)
                .frame(width: 60, alignment: .trailing)
        }
    }
}
