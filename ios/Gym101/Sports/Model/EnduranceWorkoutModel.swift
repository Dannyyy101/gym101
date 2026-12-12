import Observation
import OSLog

/// The runs, rides and swims in Apple Health. The Training page owns it and loads it.
@MainActor
@Observable
final class EnduranceWorkoutModel {
    /// All of them, newest first. Empty until loaded.
    private(set) var workouts: [EnduranceWorkout] = []
    @ObservationIgnored private let logger = Logger(subsystem: "com.gym101.Gym101", category: "Health")

    /// The workouts of one sport, newest first.
    func workouts(of sport: EnduranceSport) -> [EnduranceWorkout] {
        workouts.filter { $0.sport == sport }
    }

    /// Reads Apple Health anew. A failed read keeps what was shown before.
    func load(from store: HealthStore) async {
        do {
            let samples = try await store.samples(of: .workout, in: DateInterval(start: .distantPast, end: .distantFuture))
            workouts = EnduranceWorkout.workouts(from: samples).sorted { $0.interval.start > $1.interval.start }
        } catch {
            logger.error("Reading workouts from Apple Health failed: \(error.localizedDescription)")
        }
    }
}
