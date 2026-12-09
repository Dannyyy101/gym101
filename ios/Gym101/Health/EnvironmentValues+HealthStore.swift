import SwiftUI

extension EnvironmentValues {
    /// Read access to Apple Health for every view. The app sets one store for all views.
    @Entry var healthStore = HealthStore()
}
