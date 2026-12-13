import Foundation

/// When the morning notification may be sent (decision 0072): before noon, so sleep data that
/// arrives later in the day doesn't announce the night again.
enum SleepNotificationTime {
    /// Hour from which no morning notification is sent anymore.
    static let latestHour = 12

    /// Whether `date` lies in the morning.
    static func isMorning(_ date: Date) -> Bool {
        Calendar.current.component(.hour, from: date) < latestHour
    }
}
