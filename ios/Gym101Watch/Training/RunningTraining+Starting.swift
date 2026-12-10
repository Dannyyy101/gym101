import Foundation

extension RunningTraining {
    /// The template as a training started now, with the values the iPhone prefilled.
    init(startingNow template: StartableTemplate) {
        self.init(
            id: UUID(),
            templateID: template.id,
            name: template.name,
            startedAt: .now,
            exercises: template.exercises.map { exercise in
                ActiveExerciseValue(exerciseID: exercise.exerciseID, sets: exercise.sets.map { ActiveSetValue(values: $0) })
            }
        )
    }
}
