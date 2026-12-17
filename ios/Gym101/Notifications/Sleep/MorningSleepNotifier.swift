import Foundation
import OSLog

/// Sends the morning notification once the sleep data of the night has arrived in Apple Health
/// (#39, decision 0059). One check at a time, so a night is never announced twice.
actor MorningSleepNotifier {
    private let store: HealthStore
    private let sender = LocalNotificationSender()
    private let sent = SentSleepNotifications()
    private let logger = Logger(subsystem: "com.gym101.Gym101", category: "Notifications")

    init(store: HealthStore) {
        self.store = store
    }

    /// Sends the notification if it is morning, today's night is recorded, and it wasn't announced
    /// yet.
    /// - Returns: `false` if Apple Health couldn't be read (e.g. while the iPhone is locked), so
    ///   HealthKit tries again later.
    func notifyIfNightArrived() async -> Bool {
        guard SleepNotificationTime.isMorning(.now) else { return true }
        let today: DaySummary?
        do {
            today = try await HealthSummaryLoader(store: store).summaries().last
        } catch {
            logger.error("Reading the night failed: \(error.localizedDescription)")
            return false
        }
        if let today, let night = Self.newNight(of: today), !sent.contains(today.day) {
            await send(SleepNotificationContent(night: night, recovery: today.recovery), for: today.day)
        }
        return true
    }

    /// The day's night if it ended on the day itself. A nap the evening before also counts as the
    /// day's night (decision 0039), but isn't a reason for a morning notification.
    private static func newNight(of summary: DaySummary) -> Night? {
        guard let night = summary.night, night.interval.end >= summary.day else { return nil }
        return night
    }

    private func send(_ content: SleepNotificationContent, for day: Date) async {
        do {
            try await sender.send(title: content.title, body: content.body, route: .today)
            sent.remember(day)
        } catch {
            logger.error("Sending the sleep notification failed: \(error.localizedDescription)")
        }
    }
}
