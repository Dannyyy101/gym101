import Foundation

/// Formats how long a workout has been running.
enum ElapsedTimeFormat {
    /// "00:13", or "1:02:03" from one hour on.
    static func format(from start: Date, to now: Date) -> String {
        let seconds = max(0, Int(now.timeIntervalSince(start)))
        let duration = Duration.seconds(seconds)
        if seconds >= 3600 {
            return duration.formatted(.time(pattern: .hourMinuteSecond))
        }
        return duration.formatted(.time(pattern: .minuteSecond(padMinuteToLength: 2)))
    }
}
