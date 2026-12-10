import HealthKit
import WatchKit

/// Creates the parts of the app once per launch, connects them to the iPhone, and gives a workout
/// session back after the app was relaunched during a training (decision 0061).
@MainActor
final class WatchAppDelegate: NSObject, WKApplicationDelegate {
    let workoutSession = WorkoutSession()
    let catalogStore = CatalogStore()
    private let trainingLink = TrainingLink()
    private(set) lazy var trainingStore = TrainingStore(link: trainingLink, workoutSession: workoutSession)

    func applicationDidFinishLaunching() {
        trainingLink.onState = { [trainingStore] in trainingStore.receive($0) }
        trainingLink.onCatalog = { [catalogStore] in catalogStore.catalog = $0 }
        trainingLink.activate()
    }

    /// Called when the iPhone opens the app for a training started there (decision 0062). The
    /// session starts right away; the training itself arrives from the iPhone shortly after.
    func handle(_ workoutConfiguration: HKWorkoutConfiguration) {
        Task { await workoutSession.start(at: trainingStore.state?.training.startedAt ?? .now) }
    }

    /// Called when watchOS relaunches the app while its workout session still runs.
    func handleActiveWorkoutRecovery() {
        Task { await workoutSession.recover() }
    }
}
