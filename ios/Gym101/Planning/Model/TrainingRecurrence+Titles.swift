extension TrainingRecurrence.Frequency {
    var title: String {
        rawValue.capitalized
    }

    /// The unit of the interval, e.g. "week".
    var unitName: String {
        switch self {
        case .daily: "day"
        case .weekly: "week"
        case .monthly: "month"
        case .yearly: "year"
        }
    }
}

extension TrainingRecurrence.Position {
    var title: String {
        switch self {
        case .nextToLast: "Next to Last"
        default: rawValue.capitalized
        }
    }
}

extension TrainingRecurrence.DayKind {
    var title: String {
        switch self {
        case .day: "day"
        case .weekday: "weekday"
        case .weekendDay: "weekend day"
        default: rawValue.capitalized
        }
    }
}
