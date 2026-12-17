import Foundation

/// The page a notification opens when it is tapped. The raw value is the id of the tab.
enum NotificationRoute: String {
    case today
    case training
    case nutrition
    case health

    /// Key of the route in the `userInfo` of a notification.
    static let userInfoKey = "route"
}
