import SwiftUI

/// The vitals of today as cards in two columns (decision 0059).
struct HealthMonitorSection: View {
    let today: DaySummary?

    private let columns = [GridItem(.flexible(), spacing: 8), GridItem(.flexible(), spacing: 8)]

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            SectionLabel("Health Monitor")
                .padding(.horizontal, 4)
            LazyVGrid(columns: columns, spacing: 8) {
                ForEach(readings) { reading in
                    VitalCard(reading: reading)
                }
            }
        }
    }

    /// Cards without values until loaded.
    private var readings: [VitalReading] {
        today?.vitals ?? Vital.allCases.map { VitalReading(vital: $0, value: nil, normalRange: nil) }
    }
}
