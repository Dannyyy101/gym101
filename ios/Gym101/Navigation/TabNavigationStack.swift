import SwiftUI

/// The navigation stack of a tab's page, driven by the tab's `TabNavigation`. Pages push values
/// (`NavigationLink(value:)`), never views, so the tab bar can take them back to the main view.
struct TabNavigationStack<Root: View>: View {
    @Environment(TabNavigation.self) private var navigation
    @ViewBuilder let root: () -> Root

    var body: some View {
        @Bindable var navigation = navigation
        NavigationStack(path: $navigation.path) {
            root()
        }
    }
}
