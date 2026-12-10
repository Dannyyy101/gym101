import HealthKit
import Observation
import OSLog

/// The HealthKit workout session of the running training (decision 0061): it measures heart rate
/// and active energy and, when the training is finished, saves it to Apple Health as a strength
/// training. At most one runs.
@MainActor
@Observable
final class WorkoutSession: NSObject {
    /// Beats per minute, `nil` until measured.
    private(set) var heartRate: Double?
    /// Kilocalories since the session started, `nil` until measured.
    private(set) var activeEnergy: Double?

    @ObservationIgnored private let healthStore = HKHealthStore()
    @ObservationIgnored private var session: HKWorkoutSession?
    @ObservationIgnored private var builder: HKLiveWorkoutBuilder?
    @ObservationIgnored private var isStarting = false
    @ObservationIgnored private let logger = Logger(subsystem: "com.gym101.Gym101.watchkitapp", category: "Health")

    private static var configuration: HKWorkoutConfiguration {
        let configuration = HKWorkoutConfiguration()
        configuration.activityType = .traditionalStrengthTraining
        configuration.locationType = .indoor
        return configuration
    }

    private static let shareTypes: Set<HKSampleType> = [HKObjectType.workoutType()]
    private static let readTypes: Set<HKObjectType> = [HKQuantityType(.heartRate), HKQuantityType(.activeEnergyBurned)]

    /// Starts a session that begins at `startDate`, unless one runs. Asks for access first.
    func start(at startDate: Date) async {
        guard session == nil, !isStarting, HKHealthStore.isHealthDataAvailable() else { return }
        isStarting = true
        defer { isStarting = false }
        do {
            try await healthStore.requestAuthorization(toShare: Self.shareTypes, read: Self.readTypes)
            let session = try HKWorkoutSession(healthStore: healthStore, configuration: Self.configuration)
            attach(session)
            session.startActivity(with: startDate)
            try await session.associatedWorkoutBuilder().beginCollection(at: startDate)
        } catch {
            logger.error("Starting the workout session failed: \(error.localizedDescription)")
        }
    }

    /// Takes over the session that still ran when watchOS relaunched the app.
    func recover() async {
        do {
            if let session = try await healthStore.recoverActiveWorkoutSession() {
                attach(session)
            }
        } catch {
            logger.error("Recovering the workout session failed: \(error.localizedDescription)")
        }
    }

    /// Ends the session and saves the workout to Apple Health, or discards it. A new session can
    /// start right away.
    func end(saving: Bool) {
        guard let session, let builder else { return }
        self.session = nil
        self.builder = nil
        heartRate = nil
        activeEnergy = nil
        session.end()
        Task { await finish(builder, saving: saving) }
    }

    private func finish(_ builder: HKLiveWorkoutBuilder, saving: Bool) async {
        do {
            try await builder.endCollection(at: .now)
            if saving {
                _ = try await builder.finishWorkout()
            } else {
                builder.discardWorkout()
            }
        } catch {
            logger.error("Ending the workout session failed: \(error.localizedDescription)")
        }
    }

    private func attach(_ session: HKWorkoutSession) {
        let builder = session.associatedWorkoutBuilder()
        builder.dataSource = HKLiveWorkoutDataSource(healthStore: healthStore, workoutConfiguration: session.workoutConfiguration)
        session.delegate = self
        builder.delegate = self
        self.session = session
        self.builder = builder
    }

    /// Shows the values measured by the builder of the running session; late values of an ended
    /// session are ignored.
    private func update(heartRate: Double?, activeEnergy: Double?, from builderID: ObjectIdentifier) {
        guard let builder, ObjectIdentifier(builder) == builderID else { return }
        if let heartRate {
            self.heartRate = heartRate
        }
        if let activeEnergy {
            self.activeEnergy = activeEnergy
        }
    }
}

extension WorkoutSession: HKWorkoutSessionDelegate {
    nonisolated func workoutSession(
        _ workoutSession: HKWorkoutSession, didChangeTo toState: HKWorkoutSessionState,
        from fromState: HKWorkoutSessionState, date: Date
    ) {}

    nonisolated func workoutSession(_ workoutSession: HKWorkoutSession, didFailWithError error: Error) {
        Logger(subsystem: "com.gym101.Gym101.watchkitapp", category: "Health")
            .error("The workout session failed: \(error.localizedDescription)")
    }
}

extension WorkoutSession: HKLiveWorkoutBuilderDelegate {
    nonisolated func workoutBuilderDidCollectEvent(_ workoutBuilder: HKLiveWorkoutBuilder) {}

    nonisolated func workoutBuilder(_ workoutBuilder: HKLiveWorkoutBuilder, didCollectDataOf collectedTypes: Set<HKSampleType>) {
        let heartRate = workoutBuilder.statistics(for: HKQuantityType(.heartRate))?
            .mostRecentQuantity()?.doubleValue(for: .count().unitDivided(by: .minute()))
        let activeEnergy = workoutBuilder.statistics(for: HKQuantityType(.activeEnergyBurned))?
            .sumQuantity()?.doubleValue(for: .kilocalorie())
        let builderID = ObjectIdentifier(workoutBuilder)
        Task { @MainActor in
            update(heartRate: heartRate, activeEnergy: activeEnergy, from: builderID)
        }
    }
}
