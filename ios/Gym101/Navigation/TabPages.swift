import SwiftUI

/// The pages of the tabs. A page is created the first time its tab is selected and then stays,
/// hidden while another tab is selected, so it keeps its data, scroll position, and navigation
/// path, like in Apple's apps (decision 0056).
struct TabPages: View {
    let tabs: [AppTab]
    let selection: AppTab.ID
    let navigations: TabNavigations
    @State private var openedTabIDs: Set<AppTab.ID> = []

    var body: some View {
        ZStack {
            ForEach(openedTabs) { tab in
                page(for: tab)
            }
        }
        .onChange(of: selection, initial: true) { rememberSelection() }
    }

    /// The tabs whose page exists: those opened before and the selected one.
    private var openedTabs: [AppTab] {
        tabs.filter { openedTabIDs.contains($0.id) || $0.id == selection }
    }

    private func page(for tab: AppTab) -> some View {
        let isSelected = tab.id == selection
        return tab.page
            .environment(navigations.navigation(for: tab.id))
            .opacity(isSelected ? 1 : 0)
            .allowsHitTesting(isSelected)
            .accessibilityHidden(!isSelected)
    }

    private func rememberSelection() {
        openedTabIDs.insert(selection)
    }
}
