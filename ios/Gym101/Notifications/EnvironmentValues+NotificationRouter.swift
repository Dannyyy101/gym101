import SwiftUI

extension EnvironmentValues {
    /// Receives taps on notifications for every view. The app sets one router for all views.
    @Entry var notificationRouter: NotificationRouter = MainActor.assumeIsolated { NotificationRouter() }
}
