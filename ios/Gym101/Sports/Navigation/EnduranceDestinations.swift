import SwiftUI

extension View {
    /// The pages of the endurance sports. Applied to the root of a navigation stack.
    func enduranceDestinations() -> some View {
        navigationDestination(for: EnduranceHistoryRoute.self) { route in
            EnduranceHistoryPage(sport: route.sport)
        }
    }
}
