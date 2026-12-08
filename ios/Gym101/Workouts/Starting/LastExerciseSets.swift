import Foundation
import SwiftData

/// Finds the sets an exercise was last done with, in the finished workouts on this device.
@MainActor
enum LastExerciseSets {
    /// Workouts read per fetch. Most exercises are found in the last few workouts.
    private static let batchSize = 20

    /// Exercise id → the sets of its first entry in the most recent workout that contains it.
    /// Exercises never done are missing.
    static func find(for exerciseIDs: Set<UUID>, in context: ModelContext) throws -> [UUID: [WorkoutSetValue]] {
        var found: [UUID: [WorkoutSetValue]] = [:]
        var offset = 0
        while found.count < exerciseIDs.count {
            let batch = try newestWorkouts(offset: offset, in: context)
            if batch.isEmpty { break }
            collect(from: batch, into: &found, for: exerciseIDs)
            offset += batch.count
        }
        return found
    }

    /// One batch of workouts, newest first.
    private static func newestWorkouts(offset: Int, in context: ModelContext) throws -> [WorkoutRecord] {
        var descriptor = FetchDescriptor<WorkoutRecord>(
            predicate: WorkoutRecord.visible,
            sortBy: [SortDescriptor(\.startedAt, order: .reverse)]
        )
        descriptor.fetchOffset = offset
        descriptor.fetchLimit = batchSize
        return try context.fetch(descriptor)
    }

    /// Adds the sets of exercises not found yet. `workouts` are newest first.
    private static func collect(
        from workouts: [WorkoutRecord], into found: inout [UUID: [WorkoutSetValue]], for exerciseIDs: Set<UUID>
    ) {
        for workout in workouts {
            for exercise in workout.exercises where exerciseIDs.contains(exercise.exerciseID) {
                if found[exercise.exerciseID] == nil {
                    found[exercise.exerciseID] = exercise.sets
                }
            }
        }
    }
}
