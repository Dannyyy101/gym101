import SwiftUI

extension View {
    /// The pages of planned trainings that can be pushed. Applied to the root of a navigation
    /// stack.
    func planningDestinations() -> some View {
        navigationDestination(for: PlannedTrainingRoute.self) { route in
            PlannedTrainingPage(route: route)
        }
        .navigationDestination(for: InvitedTrainingRoute.self) { route in
            InvitedTrainingPage(route: route)
        }
    }
}
