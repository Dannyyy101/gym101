/// The navigation paths of all tabs, one per tab, so every tab keeps where the user left it
/// (decision 0056). `ContentView` owns it.
@MainActor
final class TabNavigations {
    private var navigations: [AppTab.ID: TabNavigation] = [:]

    /// The tab's navigation, created the first time it is asked for.
    func navigation(for tabID: AppTab.ID) -> TabNavigation {
        if let navigation = navigations[tabID] {
            return navigation
        }
        let navigation = TabNavigation()
        navigations[tabID] = navigation
        return navigation
    }
}
