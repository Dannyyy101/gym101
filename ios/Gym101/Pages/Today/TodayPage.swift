import SwiftUI

/// The start page: today's recovery, strain, sleep, stress, energy, health monitor, and body
/// weight (decisions 0039, 0044, 0059, 0080).
struct TodayPage: View {
    @Environment(\.healthStore) private var healthStore
    @Environment(\.scenePhase) private var scenePhase
    @State private var model = HealthSummaryModel()
    @State private var weights = WeightModel()

    var body: some View {
        TabNavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    TodayRingsCard(today: model.today)
                    StressAndEnergySection(today: model.today)
                    HealthMonitorSection(today: model.today)
                    WeightSection(latest: weights.latest)
                }
                .padding(.vertical, 8)
            }
            .scrollIndicators(.hidden)
            .pageBackground()
            .navigationTitle("Today")
            .profileAvatarToolbar()
            .navigationBarTitleDisplayMode(.large)
            .refreshable { await load() }
            .todayDestinations()
            .weightDestinations()
        }
        .environment(model)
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

    /// Reads the summaries and the body weights from Apple Health anew.
    private func load() async {
        await model.load(from: healthStore)
        await weights.load(from: healthStore)
    }
}

#Preview {
    TodayPage()
        .previewEnvironment()
}
