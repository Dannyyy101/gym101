import SwiftUI

/// The Health page: the biological age and the body weight (decisions 0080 and 0086).
struct HealthPage: View {
    @Environment(\.healthStore) private var healthStore
    @Environment(\.scenePhase) private var scenePhase
    @State private var biologicalAge = BiologicalAgeModel()
    @State private var weights = WeightModel()

    var body: some View {
        TabNavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    BiologicalAgeSection(values: biologicalAge.values)
                    WeightSection(latest: weights.latest)
                }
                .padding(.vertical, 8)
            }
            .scrollIndicators(.hidden)
            .pageBackground()
            .navigationTitle("Health")
            .profileAvatarToolbar()
            .navigationBarTitleDisplayMode(.large)
            .refreshable { await load() }
            .weightDestinations()
        }
        .environment(weights)
        .task {
            await healthStore.requestReadAccess()
            await load()
        }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active {
                Task { await load() }
            }
        }
    }

    /// Reads the biological age's values and the body weights from Apple Health anew.
    private func load() async {
        await biologicalAge.load(from: healthStore)
        await weights.load(from: healthStore)
    }
}

#Preview {
    HealthPage()
        .previewEnvironment()
}
