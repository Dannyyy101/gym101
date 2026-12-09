import Foundation

/// Text for durations and times on the Today pages.
enum TimeFormat {
    /// A duration as hours and minutes, e.g. "7:12".
    static func clock(_ duration: TimeInterval) -> String {
        Duration.seconds(duration).formatted(.time(pattern: .hourMinute))
    }

    /// A duration in words, e.g. "7h 12m" or "45m".
    static func words(_ duration: TimeInterval) -> String {
        Duration.seconds(duration).formatted(.units(allowed: [.hours, .minutes], width: .narrow))
    }

    /// The time of day, e.g. "23:40".
    static func time(_ date: Date) -> String {
        date.formatted(date: .omitted, time: .shortened)
    }
}
