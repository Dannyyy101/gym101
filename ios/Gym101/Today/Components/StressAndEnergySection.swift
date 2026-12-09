import SwiftUI

/// The stress and the energy of today (decision 0044).
struct StressAndEnergySection: View {
    let today: DaySummary?

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            SectionLabel("Stress and Energy")
                .padding(.horizontal, 4)
            NavigationLink(value: TodayRoute.stress) {
                StressCard(stress: today?.stress)
            }
            .buttonStyle(.plain)
            EnergyCard(energy: today?.energy)
        }
    }
}
