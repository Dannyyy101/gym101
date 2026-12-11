extension ActiveExerciseValue {
    /// Whether the exercise is done: it has sets and all of them are checked off.
    var isCompleted: Bool {
        !sets.isEmpty && sets.allSatisfy(\.isCompleted)
    }
}
