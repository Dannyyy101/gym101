import SwiftData
import SwiftUI

struct ContentView: View {
    @Environment(AuthSession.self) private var auth
    @Environment(\.notificationRouter) private var notificationRouter
    @Query private var accounts: [LocalAccount]
    @State private var selectedTabID = AppTab.today.id
    @State private var navigation = TabNavigation()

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
            selectedPage

            AppTabBar(tabs: AppTab.all, selection: $selectedTabID, onReselect: navigation.popToRoot)
                .padding(.horizontal, 20)
        }
        .background(AppColor.background.ignoresSafeArea())
        .environment(navigation)
        .onChange(of: selectedTabID) { navigation.popToRoot() }
        .activeWorkoutSheet()
        .onChange(of: notificationRouter.pendingRoute, initial: true) { openPendingRoute() }
    }

    private func openPendingRoute() {
        guard let route = notificationRouter.consumeRoute() else { return }
        navigation.popToRoot()
        selectedTabID = route.rawValue
    }

    private var selectedPage: AnyView? {
        AppTab.all.first { $0.id == selectedTabID }?.page
    }
}

#Preview {
    ContentView()
        .previewEnvironment()
}
