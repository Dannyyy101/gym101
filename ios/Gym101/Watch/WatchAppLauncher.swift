import HealthKit
import OSLog
import WatchConnectivity

/// Opens the watch app for a training started on the iPhone, so its workout session starts right
/// away (decision 0062).
struct WatchAppLauncher {
    private static let healthStore = HKHealthStore()
    private let logger = Logger(subsystem: "com.gym101.Gym101", category: "TrainingLink")

    /// Whether an Apple Watch with the watch app is paired. The watch may still be off or away.
    var isAvailable: Bool {
        guard WCSession.isSupported() else { return false }
        let session = WCSession.default
        return session.activationState == .activated && session.isPaired && session.isWatchAppInstalled
    }

    /// Opens the watch app with a strength training. If the watch can't be reached, the training
    /// runs on the iPhone only.
    func launch() {
        let configuration = HKWorkoutConfiguration()
        configuration.activityType = .traditionalStrengthTraining
        configuration.locationType = .indoor
        Self.healthStore.startWatchApp(with: configuration) { [logger] _, error in
            if let error {
                logger.error("Opening the watch app failed: \(error.localizedDescription)")
            }
        }
    }
}
