import Foundation

/// The days the biological age looks back on (decision 0086).
enum BiologicalAgeWindow {
    static let dayCount = 60
    /// Days with a value that a mean over the window needs.
    static let minimumDays = 7
    static let vo2MaxDayCount = 30

    /// The last 60 full days: today isn't over yet, so it doesn't count.
    static func days(before now: Date) -> DayRange {
        let calendar = Calendar.current
        let first = calendar.date(byAdding: .day, value: -dayCount, to: now) ?? now
        let last = calendar.date(byAdding: .day, value: -1, to: now) ?? now
        return DayRange(from: first, through: last)
    }

    /// The last 30 days up to now, for VO2 max.
    static func vo2MaxInterval(before now: Date) -> DateInterval {
        DateInterval(start: Calendar.current.date(byAdding: .day, value: -vo2MaxDayCount, to: now) ?? now, end: now)
    }

    /// The mean of one value per day, `nil` with fewer than 7 days.
    static func mean(ofDailyValues values: [Double]) -> Double? {
        guard values.count >= minimumDays else { return nil }
        return values.reduce(0, +) / Double(values.count)
    }
}
