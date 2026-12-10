extension TrainingRecurrence.Ordinal {
    /// Whether `day` is the day of its month this ordinal names.
    func matches(_ day: CalendarDay) -> Bool {
        let candidates = candidateDays(inMonthOf: day)
        guard let index = index(count: candidates.count) else { return false }
        return candidates[index] == day
    }

    /// The days of the month of `day` that are of the counted kind.
    private func candidateDays(inMonthOf day: CalendarDay) -> [CalendarDay] {
        let first = day.adding(days: 1 - day.day)
        return (0..<day.daysInMonth)
            .map { first.adding(days: $0) }
            .filter { self.day.includes(weekday: $0.weekday) }
    }

    /// `nil` if the month has too few such days.
    private func index(count: Int) -> Int? {
        let index = switch position {
        case .first: 0
        case .second: 1
        case .third: 2
        case .fourth: 3
        case .fifth: 4
        case .nextToLast: count - 2
        case .last: count - 1
        }
        return (0..<count).contains(index) ? index : nil
    }
}

extension TrainingRecurrence.DayKind {
    /// Whether a day with this weekday (1 = Monday) is of this kind.
    func includes(weekday: Int) -> Bool {
        switch self {
        case .monday: weekday == 1
        case .tuesday: weekday == 2
        case .wednesday: weekday == 3
        case .thursday: weekday == 4
        case .friday: weekday == 5
        case .saturday: weekday == 6
        case .sunday: weekday == 7
        case .day: true
        case .weekday: weekday <= 5
        case .weekendDay: weekday >= 6
        }
    }
}
