import Foundation

/// The progress of an exercise in the finished workouts on this device.
enum ProgressHistory {
    /// One point per workout in `interval` that has a value for the exercise, oldest first.
    static func points(
        of exerciseID: UUID, measuredBy metric: ProgressMetric, in interval: DateInterval, from workouts: [WorkoutRecord]
    ) -> [ProgressPoint] {
        workouts
            .filter { $0.pendingChange != .delete && interval.contains($0.startedAt) }
            .compactMap { point(of: exerciseID, measuredBy: metric, in: $0) }
            .sorted { $0.date < $1.date }
    }

    /// The workout's best value over all sets of the exercise, `nil` without one.
    private static func point(
        of exerciseID: UUID, measuredBy metric: ProgressMetric, in workout: WorkoutRecord
    ) -> ProgressPoint? {
        let values = workout.exercises
            .filter { $0.exerciseID == exerciseID }
            .flatMap(\.sets)
            .compactMap(metric.value(of:))
        return values.max().map { ProgressPoint(id: workout.id, date: workout.startedAt, value: $0) }
    }
}
