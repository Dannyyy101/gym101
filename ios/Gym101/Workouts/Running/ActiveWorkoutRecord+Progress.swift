import Foundation

extension ActiveWorkoutRecord {
    var completedSetCount: Int {
        exercises.reduce(0) { $0 + $1.sets.filter(\.isCompleted).count }
    }

    var uncompletedSetCount: Int {
        exercises.reduce(0) { $0 + $1.sets.filter { !$0.isCompleted }.count }
    }

    /// Starts the rest timer after a set of `exerciseID`.
    func startRest(seconds: Int, after exerciseID: UUID) {
        restEndsAt = Date.now.addingTimeInterval(TimeInterval(seconds))
        restExerciseID = exerciseID
    }

    func skipRest() {
        restEndsAt = nil
        restExerciseID = nil
    }
}
