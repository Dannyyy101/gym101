import SwiftData
import SwiftUI

@main
struct Gym101App: App {
    private let modelContainer: ModelContainer
    @State private var authSession: AuthSession
    @State private var syncCoordinator: SyncCoordinator
    private let healthStore = HealthStore()
    private let notificationRouter = NotificationRouter()
    private let trainingLink = TrainingLink()
    private let phoneTrainingSync: PhoneTrainingSync
    private let watchCatalogPublisher: WatchCatalogPublisher
    private let enduranceFeedCoordinator: EnduranceFeedCoordinator
    @Environment(\.scenePhase) private var scenePhase

    init() {
        let container = Self.makeModelContainer()
        modelContainer = container
        let authSession = AuthSession(modelContainer: container)
        _authSession = State(initialValue: authSession)
        let syncCoordinator = SyncCoordinator(modelContainer: container, authSession: authSession)
        _syncCoordinator = State(initialValue: syncCoordinator)
        phoneTrainingSync = PhoneTrainingSync(link: trainingLink, modelContainer: container, syncCoordinator: syncCoordinator)
        watchCatalogPublisher = WatchCatalogPublisher(link: trainingLink, modelContainer: container)
        enduranceFeedCoordinator = EnduranceFeedCoordinator(
            modelContainer: container, authSession: authSession, store: healthStore
        )
        notificationRouter.activate()
        NavigationBarStyle.apply()
        observeSleep()
        observeWorkouts()
        connectWatch()
    }

    /// Exchanges templates and the running workout with Apple Watch (decision 0061).
    private func connectWatch() {
        phoneTrainingSync.start()
        watchCatalogPublisher.start()
        trainingLink.activate()
    }

    /// Announces the night in the morning, once its sleep data arrives (decision 0059).
    private func observeSleep() {
        let notifier = MorningSleepNotifier(store: healthStore)
        healthStore.observeChanges(of: .sleep) { await notifier.notifyIfNightArrived() }
    }

    /// Posts runs, rides and swims to the Feed once they arrive in Apple Health, also in the
    /// background (decision 0082).
    private func observeWorkouts() {
        let coordinator = enduranceFeedCoordinator
        healthStore.observeChanges(of: .workout) { await coordinator.upload() }
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .reportsTrainingToWatch()
                .environment(authSession)
                .environment(syncCoordinator)
                .environment(\.healthStore, healthStore)
                .environment(\.notificationRouter, notificationRouter)
                .environment(\.phoneTrainingSync, phoneTrainingSync)
                .tint(AppColor.accent)
                .task { await healthStore.requestReadAccess() }
                .task { await NotificationPermission().request() }
        }
        .modelContainer(modelContainer)
        .onChange(of: scenePhase, initial: true) { _, phase in
            if phase == .active {
                syncCoordinator.requestSync()
                Task { await enduranceFeedCoordinator.upload() }
            }
        }
    }

    private static func makeModelContainer() -> ModelContainer {
        do {
            return try ModelContainer(
                for: ExerciseRecord.self, WorkoutTemplateRecord.self, WorkoutRecord.self, FoodEntryRecord.self,
                ActiveWorkoutRecord.self, CategoryRecord.self, SyncState.self, LocalAccount.self,
                PlannedTrainingRecord.self, TrainingInvitationRecord.self, EnduranceUploadState.self,
                PostedEnduranceWorkout.self, TemplateUpdateRecord.self
            )
        } catch {
            fatalError("Failed to open the local database: \(error)")
        }
    }
}
