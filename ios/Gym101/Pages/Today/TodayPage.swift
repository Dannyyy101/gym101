import SwiftUI

/// The start page: today's recovery, strain, and sleep (decision 0039).
struct TodayPage: View {
    @Environment(\.healthStore) private var healthStore
    @Environment(\.scenePhase) private var scenePhase
    @State private var model = HealthSummaryModel()

    var body: some View {
        TabNavigationStack {
            ScrollView {
                TodayRingsCard(today: model.today)
                    .padding(.vertical, 8)
            }
            .scrollIndicators(.hidden)
            .pageBackground()
            .navigationTitle("Today")
            .navigationBarTitleDisplayMode(.large)
            .refreshable { await model.load(from: healthStore) }
            .todayDestinations()
        }
        .environment(model)
        .task {
            await healthStore.requestReadAccess()
            await model.load(from: healthStore)
        }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active {
                Task { await model.load(from: healthStore) }
            }
        }
    }
}

#Preview {
    TodayPage()
        .previewEnvironment()
}
