import SwiftUI
import UIKit

/// Colors the system navigation bar titles in the app's text color. Sizes and fonts stay
/// the system ones, so the bar behaves exactly like in Apple's apps.
enum NavigationBarStyle {
    /// Applies the style to every navigation bar of the app. Call once at launch.
    static func apply() {
        let titleColor = UIColor(AppColor.text)
        UINavigationBar.appearance().titleTextAttributes = [.foregroundColor: titleColor]
        UINavigationBar.appearance().largeTitleTextAttributes = [.foregroundColor: titleColor]
    }
}
