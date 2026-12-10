import Foundation
import SwiftData

/// Starts a workout from a template.
@MainActor
enum WorkoutStarter {
    /// Starts the template as the running workout, prefilled with the values of the last time
    /// each exercise was done. Does nothing if a workout is already running.
    static func start(_ template: WorkoutTemplateRecord, in context: ModelContext) throws {
        try start(templateID: template.id, name: template.name, exercises: template.exercises, in: context)
    }

    /// Like `start(_:in:)`, for a template that isn't stored on this device: a friend's.
    static func start(
        templateID: UUID, name: String, exercises templateExercises: [TemplateExerciseValue], in context: ModelContext
    ) throws {
        guard try context.fetchCount(FetchDescriptor<ActiveWorkoutRecord>()) == 0 else { return }
        let exerciseIDs = Set(templateExercises.map(\.exerciseID))
        let lastSets = try LastExerciseSets.find(for: exerciseIDs, in: context)
        let exercises = templateExercises.map { ActiveExerciseValue(template: $0, lastSets: lastSets[$0.exerciseID] ?? []) }
        let workout = ActiveWorkoutRecord(
            id: UUID(), templateID: templateID, name: name, startedAt: .now, exercises: exercises
        )
        context.insert(workout)
        try context.save()
    }
}
