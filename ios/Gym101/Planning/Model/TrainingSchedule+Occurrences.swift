extension TrainingSchedule {
    /// The trainings of this schedule on `day`.
    func occurrences(on day: CalendarDay) -> [ScheduledOccurrence] {
        guard recurrence != nil else {
            return date == day ? [ScheduledOccurrence(originalDate: date, date: date, templateID: templateID)] : []
        }
        return unchangedOccurrences(on: day) + replacedOccurrences(on: day)
    }

    /// The occurrence the rule puts on `originalDate`, as it takes place; `nil` if removed.
    func occurrence(originallyOn originalDate: CalendarDay) -> ScheduledOccurrence? {
        if let exception = exceptions.first(where: { $0.date == originalDate }) {
            return exception.replacement.map {
                ScheduledOccurrence(originalDate: originalDate, date: $0.date, templateID: $0.templateID)
            }
        }
        guard isRuleDay(originalDate) else { return nil }
        return ScheduledOccurrence(originalDate: originalDate, date: originalDate, templateID: templateID)
    }

    /// Whether the series has an occurrence before the one on `originalDate`.
    func hasOccurrence(before originalDate: CalendarDay) -> Bool {
        var day = date
        while day < originalDate {
            if occurrence(originallyOn: day) != nil { return true }
            day = day.adding(days: 1)
        }
        return false
    }

    private func isRuleDay(_ day: CalendarDay) -> Bool {
        recurrence?.occurs(on: day, startingOn: date) ?? (day == date)
    }

    private func unchangedOccurrences(on day: CalendarDay) -> [ScheduledOccurrence] {
        guard isRuleDay(day), !exceptions.contains(where: { $0.date == day }) else { return [] }
        return [ScheduledOccurrence(originalDate: day, date: day, templateID: templateID)]
    }

    private func replacedOccurrences(on day: CalendarDay) -> [ScheduledOccurrence] {
        exceptions.compactMap { exception in
            guard let replacement = exception.replacement, replacement.date == day else { return nil }
            return ScheduledOccurrence(originalDate: exception.date, date: day, templateID: replacement.templateID)
        }
    }
}
