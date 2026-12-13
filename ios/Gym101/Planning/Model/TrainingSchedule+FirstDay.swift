extension TrainingSchedule {
    /// The earliest day this schedule puts a training on: its start, or an occurrence moved before it.
    var firstDay: CalendarDay {
        let movedDays = exceptions.compactMap { $0.replacement?.date }
        return movedDays.reduce(date) { min($0, $1) }
    }
}
