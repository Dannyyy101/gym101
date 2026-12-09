import Foundation

/// Title and text of the morning notification about the night (decision 0059): a short verdict
/// by recovery level, the time asleep, and the recovery.
struct SleepNotificationContent {
    let title: String
    let body: String

    init(night: Night, recovery: Recovery?) {
        let sleep = TimeFormat.words(night.asleepDuration)
        guard let recovery else {
            title = "Good morning ☀️"
            body = "You slept \(sleep)."
            return
        }
        title = Self.title(for: recovery.level)
        body = "\(sleep) of sleep, \(recovery.score)% recovery. \(Self.advice(for: recovery.level))"
    }

    private static func title(for level: RecoveryLevel) -> String {
        switch level {
        case .high: "Fully charged ⚡"
        case .medium: "Solid night 👊"
        case .low: "Running on fumes 🪫"
        }
    }

    private static func advice(for level: RecoveryLevel) -> String {
        switch level {
        case .high: "Go hit it hard today."
        case .medium: "Train, but don't chase PRs."
        case .low: "Today is for recovery."
        }
    }
}
