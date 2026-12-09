import Foundation

/// The numbers shown for a workout in the feed.
struct FeedWorkoutTotals {
    let duration: TimeInterval
    let setCount: Int
    /// Sum of weight × reps over all sets that have both.
    let volumeKg: Double

    init(_ workout: Components.Schemas.Workout) {
        let fields = workout.value1
        let sets = fields.exercises.flatMap(\.sets)
        duration = max(0, fields.endedAt.timeIntervalSince(fields.startedAt))
        setCount = sets.count
        volumeKg = sets.reduce(0) { $0 + ($1.weightKg ?? 0) * Double($1.reps ?? 0) }
    }
}
