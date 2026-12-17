import SwiftData

/// Adds exercises to the running workout (decision 0084).
@MainActor
enum WorkoutExerciseAdder {
    /// Adds the exercise at the end with one set, with a row per side if it is tracked per side,
    /// prefilled with the values of the last time it was done.
    static func add(_ exercise: ExerciseRecord, to workout: ActiveWorkoutRecord, in context: ModelContext) throws {
        let lastSets = try LastExerciseSets.find(for: [exercise.id], in: context)[exercise.id] ?? []
        let newEntry = TemplateExerciseDraft(exerciseID: exercise.id, perSide: exercise.unilateral).value
        var added = ActiveExerciseValue(template: newEntry, lastSets: lastSets)
        added.isAdded = true
        workout.exercises.append(added)
        try context.save()
    }
}
