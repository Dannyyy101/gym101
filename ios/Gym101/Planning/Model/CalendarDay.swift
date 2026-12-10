import Foundation

/// A day of the Gregorian calendar without time and time zone, as the API writes it
/// (`2026-12-31`). Planned trainings are on days, not at times (decision 0063).
struct CalendarDay: Hashable, Comparable {
    private static let secondsPerDay: TimeInterval = 86_400

    /// Calculations run in UTC, where every day has the same length.
    private static let utc: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = .gmt
        return calendar
    }()

    /// Days since 1970-01-01.
    private let number: Int

    private init(number: Int) {
        self.number = number
    }

    /// `nil` if the values don't name a real day.
    init?(year: Int, month: Int, day: Int) {
        let components = DateComponents(year: year, month: month, day: day)
        guard let date = Self.utc.date(from: components) else { return nil }
        self.init(number: Int((date.timeIntervalSince1970 / Self.secondsPerDay).rounded(.down)))
        guard self.year == year, self.month == month, self.day == day else { return nil }
    }

    /// The day `date` falls on for someone in the time zone of `calendar`.
    init(date: Date, calendar: Calendar = .current) {
        var gregorian = Calendar(identifier: .gregorian)
        gregorian.timeZone = calendar.timeZone
        let parts = gregorian.dateComponents([.year, .month, .day], from: date)
        let utcDate = Self.utc.date(from: parts) ?? date
        self.init(number: Int((utcDate.timeIntervalSince1970 / Self.secondsPerDay).rounded(.down)))
    }

    init?(apiValue: String) {
        let parts = apiValue.split(separator: "-").compactMap { Int($0) }
        guard parts.count == 3 else { return nil }
        self.init(year: parts[0], month: parts[1], day: parts[2])
    }

    static var today: CalendarDay {
        CalendarDay(date: .now)
    }

    static func < (lhs: CalendarDay, rhs: CalendarDay) -> Bool {
        lhs.number < rhs.number
    }

    var year: Int { Self.utc.component(.year, from: utcDate) }
    var month: Int { Self.utc.component(.month, from: utcDate) }
    var day: Int { Self.utc.component(.day, from: utcDate) }

    /// 1 (Monday) to 7 (Sunday), as the API counts weekdays.
    var weekday: Int {
        (Self.utc.component(.weekday, from: utcDate) + 5) % 7 + 1
    }

    var daysInMonth: Int {
        Self.utc.range(of: .day, in: .month, for: utcDate)?.count ?? 31
    }

    var apiValue: String {
        String(format: "%04d-%02d-%02d", year, month, day)
    }

    /// The start of this day in the device's time zone, for showing and picking it.
    var localDate: Date {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = .current
        return calendar.date(from: DateComponents(year: year, month: month, day: day)) ?? utcDate
    }

    func adding(days: Int) -> CalendarDay {
        CalendarDay(number: number + days)
    }

    func days(until other: CalendarDay) -> Int {
        other.number - number
    }

    private var utcDate: Date {
        Date(timeIntervalSince1970: TimeInterval(number) * Self.secondsPerDay)
    }
}

extension CalendarDay: Codable {
    init(from decoder: any Decoder) throws {
        let container = try decoder.singleValueContainer()
        guard let day = CalendarDay(apiValue: try container.decode(String.self)) else {
            throw DecodingError.dataCorruptedError(in: container, debugDescription: "Not a day")
        }
        self = day
    }

    func encode(to encoder: any Encoder) throws {
        var container = encoder.singleValueContainer()
        try container.encode(apiValue)
    }
}
