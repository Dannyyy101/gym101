import SwiftUI

extension View {
    /// The weight page (`WeightRoute`). Applied to the root of a navigation stack.
    func weightDestinations() -> some View {
        navigationDestination(for: WeightRoute.self) { _ in
            WeightPage()
        }
    }
}
