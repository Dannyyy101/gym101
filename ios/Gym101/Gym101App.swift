import SwiftData
import SwiftUI

@main
struct Gym101App: App {
    private let modelContainer: ModelContainer
    @State private var authSession: AuthSession
    @State private var syncCoordinator: SyncCoordinator
    private let healthStore = HealthStore()
    private let notificationRouter = NotificationRouter()
    @Environment(\.scenePhase) private var scenePhase

    init() {
        let container = Self.makeModelContainer()
        modelContainer = container
        let authSession = AuthSession(modelContainer: container)
        _authSession = State(initialValue: authSession)
        _syncCoordinator = State(initialValue: SyncCoordinator(modelContainer: container, authSession: authSession))
        notificationRouter.activate()
        NavigationBarStyle.apply()
        observeSleep()
    }

    /// Announces the night in the morning, once its sleep data arrives (decision 0059).
    private func observeSleep() {
        let notifier = MorningSleepNotifier(store: healthStore)
        healthStore.observeChanges(of: .sleep) { await notifier.notifyIfNightArrived() }
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(authSession)
                .environment(syncCoordinator)
                .environment(\.healthStore, healthStore)
                .environment(\.notificationRouter, notificationRouter)
                .tint(AppColor.accent)
                .task { await healthStore.requestReadAccess() }
                .task { await NotificationPermission().request() }
        }
        .modelContainer(modelContainer)
        .onChange(of: scenePhase, initial: true) { _, phase in
            if phase == .active {
                syncCoordinator.requestSync()
            }
        }
    }

    private static func makeModelContainer() -> ModelContainer {
        do {
            return try ModelContainer(
                for: ExerciseRecord.self, WorkoutTemplateRecord.self, WorkoutRecord.self, FoodEntryRecord.self,
                ActiveWorkoutRecord.self, CategoryRecord.self, SyncState.self, LocalAccount.self
            )
        } catch {
            fatalError("Failed to open the local database: \(error)")
        }
    }
}
