import Foundation

/// When a food is tracked on a day.
enum TrackingTime {
    /// The current time of day on `day`: right now if `day` is today.
    static func now(on day: Date, calendar: Calendar = .current, now: Date = .now) -> Date {
        let time = calendar.dateComponents([.hour, .minute], from: now)
        return calendar.date(bySettingHour: time.hour ?? 0, minute: time.minute ?? 0, second: 0, of: day) ?? now
    }
}
