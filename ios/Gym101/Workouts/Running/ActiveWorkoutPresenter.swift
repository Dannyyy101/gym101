import SwiftData
import SwiftUI

/// Shows the running workout as a sheet over the app whenever one exists, also after the app
/// was restarted. "Finish" replaces it with the success screen; "Done" or "Discard Workout" close it.
struct ActiveWorkoutPresenter: ViewModifier {
    @Query private var activeWorkouts: [ActiveWorkoutRecord]
    /// The workout just finished, shown on the success screen until the user leaves it.
    @State private var finishedWorkout: WorkoutRecord?

    func body(content: Content) -> some View {
        content.sheet(isPresented: isPresented) {
            sheetContent.interactiveDismissDisabled()
        }
    }

    @ViewBuilder
    private var sheetContent: some View {
        if let workout = activeWorkouts.first {
            ActiveWorkoutPage(workout: workout, onFinished: { finishedWorkout = $0 })
        } else if let finishedWorkout {
            WorkoutFinishedPage(workout: finishedWorkout, onDone: { self.finishedWorkout = nil })
        }
    }

    /// Follows whether a workout runs or its success screen is shown; the user can't swipe it away.
    private var isPresented: Binding<Bool> {
        Binding(get: { !activeWorkouts.isEmpty || finishedWorkout != nil }, set: { _ in })
    }
}

extension View {
    /// Shows the running workout over this view (see `ActiveWorkoutPresenter`).
    func activeWorkoutSheet() -> some View {
        modifier(ActiveWorkoutPresenter())
    }
}
