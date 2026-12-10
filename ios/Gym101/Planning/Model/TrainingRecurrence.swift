/// How a planned training repeats, with the options of the Apple Calendar app (decision 0063).
/// An empty list means: as the start date of the series.
struct TrainingRecurrence: Codable, Hashable {
    enum Frequency: String, Codable, CaseIterable {
        case daily, weekly, monthly, yearly
    }

    enum Position: String, Codable, CaseIterable {
        case first, second, third, fourth, fifth
        case nextToLast = "next_to_last"
        case last
    }

    enum DayKind: String, Codable, CaseIterable {
        case monday, tuesday, wednesday, thursday, friday, saturday, sunday, day, weekday
        case weekendDay = "weekend_day"
    }

    /// A day like "the second Tuesday" or "the last weekday" of a month.
    struct Ordinal: Codable, Hashable {
        var position: Position
        var day: DayKind
    }

    var frequency: Frequency
    /// Every how many days, weeks, months or years. Weeks start on Monday.
    var interval = 1
    /// For weekly: 1 (Monday) to 7 (Sunday).
    var weekdays: [Int] = []
    /// For monthly.
    var daysOfMonth: [Int] = []
    /// For yearly: 1 to 12.
    var months: [Int] = []
    /// For monthly and yearly.
    var ordinal: Ordinal?
    /// The last day the series may occur on.
    var until: CalendarDay?
}
