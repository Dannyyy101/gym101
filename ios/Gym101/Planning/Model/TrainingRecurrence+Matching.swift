extension TrainingRecurrence {
    /// Whether a series that starts on `start` occurs on `day`.
    func occurs(on day: CalendarDay, startingOn start: CalendarDay) -> Bool {
        isInRange(day, startingOn: start) && isInRepeatingPeriod(day, startingOn: start) && matches(day, startingOn: start)
    }

    private func isInRange(_ day: CalendarDay, startingOn start: CalendarDay) -> Bool {
        day >= start && (until.map { day <= $0 } ?? true)
    }

    /// Whether the day, week, month or year of `day` is one the interval picks.
    private func isInRepeatingPeriod(_ day: CalendarDay, startingOn start: CalendarDay) -> Bool {
        periods(from: start, to: day) % max(interval, 1) == 0
    }

    private func periods(from start: CalendarDay, to day: CalendarDay) -> Int {
        switch frequency {
        case .daily: start.days(until: day)
        case .weekly: start.adding(days: 1 - start.weekday).days(until: day) / 7
        case .monthly: (day.year - start.year) * 12 + day.month - start.month
        case .yearly: day.year - start.year
        }
    }

    /// Whether `day` is one of the days inside a repeating period.
    private func matches(_ day: CalendarDay, startingOn start: CalendarDay) -> Bool {
        switch frequency {
        case .daily:
            true
        case .weekly:
            weekdays.isEmpty ? day.weekday == start.weekday : weekdays.contains(day.weekday)
        case .monthly:
            matchesDayOfMonth(day, startingOn: start)
        case .yearly:
            matchesMonth(day, startingOn: start) && matchesDayOfMonth(day, startingOn: start)
        }
    }

    private func matchesMonth(_ day: CalendarDay, startingOn start: CalendarDay) -> Bool {
        months.isEmpty ? day.month == start.month : months.contains(day.month)
    }

    private func matchesDayOfMonth(_ day: CalendarDay, startingOn start: CalendarDay) -> Bool {
        if let ordinal {
            return ordinal.matches(day)
        }
        return daysOfMonth.isEmpty ? day.day == start.day : daysOfMonth.contains(day.day)
    }
}
