import Foundation
import SwiftData

/// Ends the running workout.
@MainActor
enum WorkoutFinisher {
    /// Saves the checked-off sets as a finished workout for the next sync and ends the running
    /// workout. Exercises without a checked-off set are left out. Returns the saved workout.
    /// `endedAt` is now, or when it was finished on Apple Watch (decision 0061). If sets or
    /// exercises were added, the app asks about the template afterwards (decision 0084).
    static func finish(_ active: ActiveWorkoutRecord, endedAt: Date = .now, in context: ModelContext) throws -> WorkoutRecord {
        let finished = finishedWorkout(from: active, endedAt: endedAt)
        context.insert(finished)
        try TemplateUpdateStore.insertQuestion(for: active, in: context)
        context.delete(active)
        try context.save()
        return finished
    }

    /// Ends the running workout without saving anything.
    static func discard(_ active: ActiveWorkoutRecord, in context: ModelContext) throws {
        context.delete(active)
        try context.save()
    }

    private static func finishedWorkout(from active: ActiveWorkoutRecord, endedAt: Date) -> WorkoutRecord {
        let exercises = active.exercises
            .map { WorkoutExerciseValue(exerciseID: $0.exerciseID, sets: $0.completedSets) }
            .filter { !$0.sets.isEmpty }
        let record = WorkoutRecord(
            id: active.id,
            templateID: active.templateID,
            name: active.name,
            startedAt: active.startedAt,
            endedAt: max(endedAt, active.startedAt),
            exercises: exercises,
            pendingChange: .create
        )
        record.localRevision += 1
        return record
    }
}
