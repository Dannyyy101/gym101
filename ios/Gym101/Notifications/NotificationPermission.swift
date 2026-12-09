import UserNotifications

/// Asks the user for the permission to show notifications.
struct NotificationPermission {
    /// Asks for the permission. The system shows its dialog only the first time.
    /// - Returns: whether notifications are allowed.
    @discardableResult
    func request() async -> Bool {
        let granted = try? await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge])
        return granted ?? false
    }
}
