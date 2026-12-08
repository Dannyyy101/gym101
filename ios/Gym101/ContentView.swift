import SwiftUI

struct ContentView: View {
    @State private var selectedTabID = AppTab.today.id

    var body: some View {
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
}
