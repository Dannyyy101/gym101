import SwiftUI

/// The Apple Watch app: starts trainings from the templates the iPhone sends and runs them
/// together with the iPhone (decision 0061).
@main
struct Gym101WatchApp: App {
    @WKApplicationDelegateAdaptor private var delegate: WatchAppDelegate

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(delegate.trainingStore)
                .environment(delegate.catalogStore)
                .environment(delegate.workoutSession)
        }
    }
}
