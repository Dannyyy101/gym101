import Observation
import UserNotifications

/// Receives taps on notifications and publishes the page to open. It also lets notifications show
/// as banners while the app is open.
@MainActor
@Observable
final class NotificationRouter: NSObject, UNUserNotificationCenterDelegate {
    /// The page of the last tapped notification, until it is consumed.
    private(set) var pendingRoute: NotificationRoute?

    /// Becomes the delegate of the notification center.
    func activate() {
        UNUserNotificationCenter.current().delegate = self
    }

    /// Returns the pending route and clears it.
    func consumeRoute() -> NotificationRoute? {
        defer { pendingRoute = nil }
        return pendingRoute
    }

    nonisolated func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification
    ) async -> UNNotificationPresentationOptions {
        [.banner, .sound]
    }

    nonisolated func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        didReceive response: UNNotificationResponse
    ) async {
        let value = response.notification.request.content.userInfo[NotificationRoute.userInfoKey] as? String
        let route = value.flatMap(NotificationRoute.init(rawValue:))
        await MainActor.run { pendingRoute = route }
    }
}
