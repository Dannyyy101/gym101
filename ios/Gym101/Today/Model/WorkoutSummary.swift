import Foundation
import HealthKit

/// A workout from Apple Health, as the strain page shows it.
struct WorkoutSummary: Identifiable {
    let id: UUID
    let activityType: HKWorkoutActivityType
    let interval: DateInterval
    /// Active energy burned in kilocalories, `nil` if the workout has none.
    let activeEnergy: Double?

    /// The workouts among the samples.
    static func summaries(from samples: [HKSample]) -> [WorkoutSummary] {
        samples.compactMap { sample in
            guard let workout = sample as? HKWorkout else { return nil }
            return WorkoutSummary(
                id: workout.uuid,
                activityType: workout.workoutActivityType,
                interval: DateInterval(start: workout.startDate, end: max(workout.startDate, workout.endDate)),
                activeEnergy: workout.statistics(for: HKQuantityType(.activeEnergyBurned))?.sumQuantity()?
                    .doubleValue(for: .kilocalorie())
            )
        }
    }
}
