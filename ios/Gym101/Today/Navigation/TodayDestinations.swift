import SwiftUI

extension View {
    /// The score pages of the Today tab (`TodayRoute`). Applied to the root of a navigation stack.
    func todayDestinations() -> some View {
        navigationDestination(for: TodayRoute.self) { route in
            switch route {
            case .recovery: RecoveryPage()
            case .strain: StrainPage()
            case .sleep: SleepPage()
            case .stress: StressPage()
            }
        }
    }
}
