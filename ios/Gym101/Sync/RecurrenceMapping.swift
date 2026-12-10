/// Converts between the repeat rule of the app and of the API.
enum RecurrenceMapping {
    static func apiRecurrence(_ recurrence: TrainingRecurrence) -> Components.Schemas.Recurrence {
        Components.Schemas.Recurrence(
            daysOfMonth: recurrence.daysOfMonth.map(Int32.init),
            frequency: .init(value2: recurrence.frequency.rawValue),
            interval: Int32(recurrence.interval),
            months: recurrence.months.map(Int32.init),
            ordinal: recurrence.ordinal.map {
                .init(day: .init(value2: $0.day.rawValue), position: .init(value2: $0.position.rawValue))
            },
            until: recurrence.until?.apiValue,
            weekdays: recurrence.weekdays.map(Int32.init)
        )
    }

    /// `nil` if the rule has a value this app version doesn't know.
    static func recurrence(_ rule: Components.Schemas.Recurrence) -> TrainingRecurrence? {
        let frequencyValue = rule.frequency.value1?.rawValue ?? rule.frequency.value2 ?? ""
        guard let frequency = TrainingRecurrence.Frequency(rawValue: frequencyValue) else { return nil }
        let ordinal = rule.ordinal.flatMap(ordinal)
        guard (ordinal == nil) == (rule.ordinal == nil) else { return nil }
        return TrainingRecurrence(
            frequency: frequency,
            interval: Int(rule.interval),
            weekdays: (rule.weekdays ?? []).map(Int.init),
            daysOfMonth: (rule.daysOfMonth ?? []).map(Int.init),
            months: (rule.months ?? []).map(Int.init),
            ordinal: ordinal,
            until: rule.until.flatMap { CalendarDay(apiValue: $0) }
        )
    }

    private static func ordinal(_ ordinal: Components.Schemas.Ordinal) -> TrainingRecurrence.Ordinal? {
        let positionValue = ordinal.position.value1?.rawValue ?? ordinal.position.value2 ?? ""
        let dayValue = ordinal.day.value1?.rawValue ?? ordinal.day.value2 ?? ""
        guard let position = TrainingRecurrence.Position(rawValue: positionValue),
              let day = TrainingRecurrence.DayKind(rawValue: dayValue) else { return nil }
        return TrainingRecurrence.Ordinal(position: position, day: day)
    }
}
