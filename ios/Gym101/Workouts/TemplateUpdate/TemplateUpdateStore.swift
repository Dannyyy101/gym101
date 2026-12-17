import Foundation
import SwiftData

/// Stores and answers the question whether a template should be updated (decision 0084).
@MainActor
enum TemplateUpdateStore {
    /// Stores the question for a workout that is about to be finished, if it has sets or exercises
    /// its template doesn't have. The caller saves the context.
    static func insertQuestion(for workout: ActiveWorkoutRecord, in context: ModelContext) throws {
        guard let templateID = workout.templateID,
              let template = try template(templateID, in: context),
              TemplateAdditions.merge(workout.exercises, into: template.exercises) != template.exercises
        else { return }
        context.insert(TemplateUpdateRecord(id: workout.id, templateID: templateID, exercises: workout.exercises))
    }

    /// Adds the sets and exercises to the template, which answers the question.
    static func accept(_ question: TemplateUpdateRecord, for template: WorkoutTemplateRecord, in context: ModelContext) throws {
        var draft = WorkoutTemplateDraft(record: template)
        draft.exercises = TemplateAdditions.merge(question.exercises, into: template.exercises)
            .map { TemplateExerciseDraft(exerciseID: $0.exerciseID, sets: $0.sets) }
        context.delete(question)
        try WorkoutTemplateStore.update(template, from: draft, in: context)
    }

    /// Keeps the template as it is, which answers the question.
    static func decline(_ question: TemplateUpdateRecord, in context: ModelContext) throws {
        context.delete(question)
        try context.save()
    }

    /// The template, `nil` if it was deleted.
    private static func template(_ id: UUID, in context: ModelContext) throws -> WorkoutTemplateRecord? {
        let descriptor = FetchDescriptor<WorkoutTemplateRecord>(predicate: #Predicate { $0.id == id })
        return try context.fetch(descriptor).first { $0.pendingChange != .delete }
    }
}
