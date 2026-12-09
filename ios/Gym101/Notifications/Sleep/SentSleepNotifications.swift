import Foundation

/// Remembers the day the last morning notification was sent for, so each night is announced only
/// once, even when Apple Health reports further changes to its sleep data.
struct SentSleepNotifications {
    private static let key = "sleepNotificationLastDay"
    private let defaults = UserDefaults.standard

    /// Whether the notification for the day (its start) was sent.
    func contains(_ day: Date) -> Bool {
        (defaults.object(forKey: Self.key) as? Date) == day
    }

    func remember(_ day: Date) {
        defaults.set(day, forKey: Self.key)
    }
}
