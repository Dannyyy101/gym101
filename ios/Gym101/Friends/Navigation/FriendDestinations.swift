import SwiftUI

extension View {
    /// The pages of the friends feature. Applied to the root of a navigation stack.
    func friendDestinations() -> some View {
        navigationDestination(for: FriendListRoute.self) { _ in
            FriendListPage()
        }
    }
}
