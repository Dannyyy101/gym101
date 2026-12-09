import UserNotifications

/// Delivers a local notification right away.
struct LocalNotificationSender {
    /// Shows a notification that opens `route` when it is tapped.
    func send(title: String, body: String, route: NotificationRoute) async throws {
        let content = UNMutableNotificationContent()
        content.title = title
        content.body = body
        content.sound = .default
        content.userInfo = [NotificationRoute.userInfoKey: route.rawValue]

        let request = UNNotificationRequest(identifier: UUID().uuidString, content: content, trigger: nil)
        try await UNUserNotificationCenter.current().add(request)
    }
}
