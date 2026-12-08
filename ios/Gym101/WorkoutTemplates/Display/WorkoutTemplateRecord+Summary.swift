extension WorkoutTemplateRecord {
    /// "6 exercises · 12 sets".
    var summary: String {
        let exerciseCount = exercises.count
        let setCount = exercises.reduce(0) { $0 + $1.sets.count }
        let exercisesText = exerciseCount == 1 ? "1 exercise" : "\(exerciseCount) exercises"
        let setsText = setCount == 1 ? "1 set" : "\(setCount) sets"
        return "\(exercisesText) · \(setsText)"
    }
}
