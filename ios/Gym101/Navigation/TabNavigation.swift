import Observation
import SwiftUI

/// The navigation path of the selected tab. `ContentView` owns it and empties it when the
/// selected tab is tapped again, which goes back to the tab's main view with the usual animation
/// (decision 0033).
@MainActor
@Observable
final class TabNavigation {
    var path = NavigationPath()

    /// Goes back to the tab's main view.
    func popToRoot() {
        path = NavigationPath()
    }
}
