/// What is on one day: the finished workouts of every sport and the planned trainings still to do
/// (decision 0081).
struct DayActivities {
    enum State {
        case completed, planned, rest
    }

    let completed: [WorkoutRecord]
    /// Runs, rides and swims from Apple Health, oldest first.
    let endurance: [EnduranceWorkout]
    let planned: [PlannedEntry]

    var state: State {
        if !completed.isEmpty || !endurance.isEmpty { return .completed }
        return planned.isEmpty ? .rest : .planned
    }
}
