extension RunningTraining {
    var completedSetCount: Int {
        exercises.reduce(0) { $0 + $1.sets.filter(\.isCompleted).count }
    }

    var uncompletedSetCount: Int {
        exercises.reduce(0) { $0 + $1.sets.filter { !$0.isCompleted }.count }
    }
}
