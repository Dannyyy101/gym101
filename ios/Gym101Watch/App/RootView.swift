import SwiftUI

/// The running training if there is one, otherwise the templates to start one from. A workout
/// session records heart rate and energy whenever a training runs (decision 0061).
struct RootView: View {
    @Environment(TrainingStore.self) private var store
    @Environment(WorkoutSession.self) private var workoutSession
    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        content
            .task(id: store.state?.training.id) { await startWorkoutSession() }
            .onChange(of: scenePhase) { _, phase in
                if phase == .active {
                    Task { await startWorkoutSession() }
                }
            }
    }

    @ViewBuilder
    private var content: some View {
        if let state = store.state {
            TrainingView(state: state)
        } else {
            TemplateListView()
        }
    }

    /// Workout sessions can only start while the app is in the foreground, so this runs again
    /// when the app comes back, e.g. for a training started on the iPhone.
    private func startWorkoutSession() async {
        guard let training = store.state?.training else { return }
        await workoutSession.start(at: training.startedAt)
    }
}
