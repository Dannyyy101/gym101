import Foundation

extension ActiveWorkoutRecord {
    /// A running workout from a training received from Apple Watch (decision 0061).
    convenience init(_ training: RunningTraining) {
        self.init(
            id: training.id,
            templateID: training.templateID,
            name: training.name,
            startedAt: training.startedAt,
            exercises: training.exercises
        )
        restEndsAt = training.restEndsAt
        restExerciseID = training.restExerciseID
    }

    /// The workout as it is sent to Apple Watch.
    var runningTraining: RunningTraining {
        RunningTraining(
            id: id,
            templateID: templateID,
            name: name,
            startedAt: startedAt,
            exercises: exercises,
            restEndsAt: restEndsAt,
            restExerciseID: restExerciseID
        )
    }

    /// Takes over the values of the same training changed on Apple Watch.
    func apply(_ training: RunningTraining) {
        name = training.name
        exercises = training.exercises
        restEndsAt = training.restEndsAt
        restExerciseID = training.restExerciseID
    }
}
