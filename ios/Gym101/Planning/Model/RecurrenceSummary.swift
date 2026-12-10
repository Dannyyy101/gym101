import Foundation

/// A repeat rule in words, e.g. "Every 2 weeks on Mon, Thu".
enum RecurrenceSummary {
    static func of(_ recurrence: TrainingRecurrence?) -> String {
        guard let recurrence else { return "Never" }
        let summary = [frequencyText(recurrence), detailText(recurrence)].compactMap { $0 }.joined(separator: " ")
        guard let until = recurrence.until else { return summary }
        return "\(summary), until \(until.localDate.formatted(.dateTime.day().month(.abbreviated).year()))"
    }

    private static func frequencyText(_ recurrence: TrainingRecurrence) -> String {
        let unit = recurrence.frequency.unitName
        return recurrence.interval == 1 ? "Every \(unit)" : "Every \(recurrence.interval) \(unit)s"
    }

    private static func detailText(_ recurrence: TrainingRecurrence) -> String? {
        if let ordinal = recurrence.ordinal {
            let months = recurrence.months.map(monthName).joined(separator: ", ")
            let text = "on the \(ordinal.position.title.lowercased()) \(ordinal.day.title)"
            return months.isEmpty ? text : "\(text) of \(months)"
        }
        if !recurrence.weekdays.isEmpty {
            return "on \(recurrence.weekdays.map(weekdayName).joined(separator: ", "))"
        }
        if !recurrence.daysOfMonth.isEmpty {
            return "on day \(recurrence.daysOfMonth.map(String.init).joined(separator: ", "))"
        }
        if !recurrence.months.isEmpty {
            return "in \(recurrence.months.map(monthName).joined(separator: ", "))"
        }
        return nil
    }

    /// `weekday` counts from 1 (Monday).
    static func weekdayName(_ weekday: Int) -> String {
        Calendar.current.shortWeekdaySymbols[weekday % 7]
    }

    static func monthName(_ month: Int) -> String {
        Calendar.current.shortMonthSymbols[month - 1]
    }
}
