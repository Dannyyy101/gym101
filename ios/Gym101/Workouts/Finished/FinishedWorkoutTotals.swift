import Foundation

/// The numbers shown for a finished workout.
struct FinishedWorkoutTotals {
    let duration: TimeInterval
    let exerciseCount: Int
    let setCount: Int
    /// Sum of weight × reps over all sets that have both.
    let volumeKg: Double

    init(_ workout: WorkoutRecord) {
        let sets = workout.exercises.flatMap(\.sets)
        duration = max(0, workout.endedAt.timeIntervalSince(workout.startedAt))
        exerciseCount = workout.exercises.count
        setCount = sets.count
        volumeKg = sets.reduce(0) { $0 + ($1.weightKg ?? 0) * Double($1.reps ?? 0) }
    }
}
