import SwiftData
import SwiftUI

/// Shows the running workout as a sheet over the app whenever one exists, also after the app
/// was restarted. Only "Finish" or "Discard Workout" close it.
struct ActiveWorkoutPresenter: ViewModifier {
    @Query private var activeWorkouts: [ActiveWorkoutRecord]

    func body(content: Content) -> some View {
        content.sheet(isPresented: isPresented) {
            if let workout = activeWorkouts.first {
                ActiveWorkoutPage(workout: workout)
                    .interactiveDismissDisabled()
            }
        }
    }

    /// Follows whether a workout runs; the sheet can't be closed by the user.
    private var isPresented: Binding<Bool> {
        Binding(get: { !activeWorkouts.isEmpty }, set: { _ in })
    }
}

extension View {
    /// Shows the running workout over this view (see `ActiveWorkoutPresenter`).
    func activeWorkoutSheet() -> some View {
        modifier(ActiveWorkoutPresenter())
    }
}
