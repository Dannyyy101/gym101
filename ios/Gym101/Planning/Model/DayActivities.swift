/// What is on one day: the finished workouts and the planned trainings still to do.
struct DayActivities {
    enum State {
        case completed, planned, rest
    }

    let completed: [WorkoutRecord]
    let planned: [PlannedEntry]

    var state: State {
        if !completed.isEmpty { return .completed }
        return planned.isEmpty ? .rest : .planned
    }
}
