import Foundation
import SwiftData

/// Builds what Apple Watch starts trainings with (decision 0061).
@MainActor
enum TrainingCatalogBuilder {
    /// Every template with exercises, by name like on the training page, each prefilled like
    /// `WorkoutStarter` does, and the exercises they contain.
    static func build(in context: ModelContext) throws -> TrainingCatalog {
        let templates = try startableTemplates(in: context)
        let exerciseIDs = Set(templates.flatMap { $0.exercises.map(\.exerciseID) })
        let lastSets = try LastExerciseSets.find(for: exerciseIDs, in: context)
        let startable = templates.map { template in
            StartableTemplate(
                id: template.id,
                name: template.name,
                exercises: template.exercises.map { prefilled($0, lastSets: lastSets[$0.exerciseID] ?? []) }
            )
        }
        return TrainingCatalog(templates: startable, exercises: try ExerciseSummaries.fetch(for: exerciseIDs, in: context))
    }

    /// The exercise with the values `WorkoutStarter` would start it with.
    private static func prefilled(_ exercise: TemplateExerciseValue, lastSets: [WorkoutSetValue]) -> TemplateExerciseValue {
        let active = ActiveExerciseValue(template: exercise, lastSets: lastSets)
        return TemplateExerciseValue(exerciseID: exercise.exerciseID, sets: active.sets.map(\.values))
    }

    /// Templates without exercises can't be started (decision 0031).
    private static func startableTemplates(in context: ModelContext) throws -> [WorkoutTemplateRecord] {
        let descriptor = FetchDescriptor<WorkoutTemplateRecord>(
            predicate: WorkoutTemplateRecord.visible, sortBy: [SortDescriptor(\.name)]
        )
        return try context.fetch(descriptor).filter { !$0.exercises.isEmpty }
    }
}
