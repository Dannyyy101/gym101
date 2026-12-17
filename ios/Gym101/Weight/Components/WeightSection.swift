import SwiftUI

/// The body weight on the Health page. Tapping it opens the weight page (decision 0080).
struct WeightSection: View {
    let latest: WeightEntry?

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            SectionLabel("Body")
                .padding(.horizontal, 4)
            NavigationLink(value: WeightRoute()) {
                WeightCard(latest: latest)
            }
            .buttonStyle(.plain)
        }
    }
}
