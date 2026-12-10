extension TrainingSchedule {
    /// The series with one occurrence moved or trained with another template.
    func replacingOccurrence(originallyOn originalDate: CalendarDay, with replacement: Replacement) -> TrainingSchedule {
        setting(Exception(date: originalDate, replacement: replacement))
    }

    /// The series without one occurrence.
    func removingOccurrence(originallyOn originalDate: CalendarDay) -> TrainingSchedule {
        setting(Exception(date: originalDate, replacement: nil))
    }

    /// The series ending before the occurrence on `originalDate`.
    func ending(before originalDate: CalendarDay) -> TrainingSchedule {
        var schedule = self
        schedule.recurrence?.until = originalDate.adding(days: -1)
        schedule.exceptions.removeAll { $0.date >= originalDate }
        return schedule
    }

    private func setting(_ exception: Exception) -> TrainingSchedule {
        var schedule = self
        schedule.exceptions.removeAll { $0.date == exception.date }
        schedule.exceptions.append(exception)
        return schedule
    }
}
