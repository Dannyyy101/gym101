import Foundation

/// A range of calendar days on this device, from the start of `first` to the end of `last`.
struct DayRange: Equatable {
    /// Start of the first day.
    let first: Date
    /// Start of the last day.
    let last: Date

    private static let calendar = Calendar.current

    /// The days from the day of `start` through the day of `end`.
    init(from start: Date, through end: Date) {
        first = Self.calendar.startOfDay(for: start)
        last = max(first, Self.calendar.startOfDay(for: end))
    }

    /// From the start of the first day to the start of the day after the last.
    var interval: DateInterval {
        DateInterval(start: first, end: Self.calendar.date(byAdding: .day, value: 1, to: last) ?? last)
    }
}
