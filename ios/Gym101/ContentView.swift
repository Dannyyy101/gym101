import SwiftUI

struct ContentView: View {
    @Environment(AuthSession.self) private var auth
    @State private var selectedTabID = AppTab.today.id

    var body: some View {
        if auth.state == .signedOut {
            SignInPage()
        } else {
            tabs
        }
    }

    private var tabs: some View {
        VStack(spacing: 0) {
            selectedPage

            AppTabBar(tabs: AppTab.all, selection: $selectedTabID)
        }
        .padding(.horizontal, 20)
        .background(AppColor.background.ignoresSafeArea())
    }

    private var selectedPage: AnyView? {
        AppTab.all.first { $0.id == selectedTabID }?.page
    }
}

#Preview {
    ContentView()
        .previewEnvironment()
}
