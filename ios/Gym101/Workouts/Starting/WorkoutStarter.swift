import Foundation
import SwiftData

/// Starts a workout from a template.
@MainActor
enum WorkoutStarter {
    /// Starts the template as the running workout, prefilled with the values of the last time
    /// each exercise was done. Does nothing if a workout is already running.
    static func start(_ template: WorkoutTemplateRecord, in context: ModelContext) throws {
        guard try context.fetchCount(FetchDescriptor<ActiveWorkoutRecord>()) == 0 else { return }
        let exerciseIDs = Set(template.exercises.map(\.exerciseID))
        let lastSets = try LastExerciseSets.find(for: exerciseIDs, in: context)
        let exercises = template.exercises.map { ActiveExerciseValue(template: $0, lastSets: lastSets[$0.exerciseID] ?? []) }
        let workout = ActiveWorkoutRecord(
            id: UUID(), templateID: template.id, name: template.name, startedAt: .now, exercises: exercises
        )
        context.insert(workout)
        try context.save()
    }
}
