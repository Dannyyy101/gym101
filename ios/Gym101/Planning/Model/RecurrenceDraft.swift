import Foundation

/// The repeat settings while they are edited.
struct RecurrenceDraft: Equatable {
    /// `nil` for "Never".
    var frequency: TrainingRecurrence.Frequency?
    var interval = 1
    var weekdays: Set<Int> = []
    var daysOfMonth: Set<Int> = []
    var months: Set<Int> = []
    var usesOrdinal = false
    var ordinal = TrainingRecurrence.Ordinal(position: .first, day: .monday)
    var hasEnd = false
    var end = Date.now

    init() {}

    init(_ recurrence: TrainingRecurrence?) {
        guard let recurrence else { return }
        frequency = recurrence.frequency
        interval = recurrence.interval
        weekdays = Set(recurrence.weekdays)
        daysOfMonth = Set(recurrence.daysOfMonth)
        months = Set(recurrence.months)
        usesOrdinal = recurrence.ordinal != nil
        ordinal = recurrence.ordinal ?? ordinal
        hasEnd = recurrence.until != nil
        end = recurrence.until?.localDate ?? end
    }

    /// The rule with only the options of its frequency, `nil` for "Never".
    func recurrence(startingOn start: CalendarDay) -> TrainingRecurrence? {
        guard let frequency else { return nil }
        var rule = TrainingRecurrence(frequency: frequency, interval: interval)
        switch frequency {
        case .daily:
            break
        case .weekly:
            rule.weekdays = weekdays.sorted()
        case .monthly:
            rule.daysOfMonth = usesOrdinal ? [] : daysOfMonth.sorted()
            rule.ordinal = usesOrdinal ? ordinal : nil
        case .yearly:
            rule.months = months.sorted()
            rule.ordinal = usesOrdinal ? ordinal : nil
        }
        rule.until = hasEnd ? max(CalendarDay(date: end), start) : nil
        return rule
    }
}
