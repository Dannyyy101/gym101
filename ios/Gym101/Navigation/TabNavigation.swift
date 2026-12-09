import Observation
import SwiftUI

/// The navigation path of one tab. `ContentView` empties it when the selected tab is tapped
/// again, which goes back to the tab's main view with the usual animation (decisions 0033, 0056).
@MainActor
@Observable
final class TabNavigation {
    var path = NavigationPath()

    /// Goes back to the tab's main view.
    func popToRoot() {
        path = NavigationPath()
    }
}
