import SwiftData
import SwiftUI

struct ContentView: View {
    @Environment(AuthSession.self) private var auth
    @Environment(\.notificationRouter) private var notificationRouter
    @Query private var accounts: [LocalAccount]
    @State private var selectedTabID = AppTab.today.id
    @State private var navigations = TabNavigations()
    @State private var isWorkoutExpanded = true

    var body: some View {
        if auth.state == .signedOut {
            SignInPage()
        } else if accounts.first?.usernameState == .missing {
            WelcomePage()
        } else {
            tabs
        }
    }

    private var tabs: some View {
        VStack(spacing: 0) {
            TabPages(tabs: AppTab.all, selection: selectedTabID, navigations: navigations)

            MinimizedWorkoutBar(onExpand: { isWorkoutExpanded = true })

            AppTabBar(tabs: AppTab.all, selection: $selectedTabID, onReselect: popSelectedTabToRoot)
                .padding(.horizontal, 20)
        }
        .background(AppColor.background.ignoresSafeArea())
        .activeWorkoutSheet(isExpanded: $isWorkoutExpanded)
        .onChange(of: notificationRouter.pendingRoute, initial: true) { openPendingRoute() }
    }

    private func popSelectedTabToRoot() {
        navigations.navigation(for: selectedTabID).popToRoot()
    }

    /// Opens the route's tab at its main view.
    private func openPendingRoute() {
        guard let route = notificationRouter.consumeRoute() else { return }
        navigations.navigation(for: route.rawValue).popToRoot()
        selectedTabID = route.rawValue
    }
}

#Preview {
    ContentView()
        .previewEnvironment()
}
