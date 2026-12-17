import SwiftData
import SwiftUI

/// Shows the running workout as a sheet over the app: when it starts and after the app was
/// restarted. Swiping it down leaves the workout running (decision 0066). "Finish" replaces it
/// with the success screen; "Done" or "Discard Workout" close it. If sets or exercises were added,
/// it asks about the template: on the success screen, or over the app if the workout was finished
/// on Apple Watch (decision 0084).
struct ActiveWorkoutPresenter: ViewModifier {
    /// Whether the user wants to see the running workout, `false` after swiping it down.
    @Binding var isExpanded: Bool
    @Query private var activeWorkouts: [ActiveWorkoutRecord]
    /// The workout just finished, shown on the success screen until the user leaves it.
    @State private var finishedWorkout: WorkoutRecord?
    /// Whether the sheet covers the app, also while it is closing.
    @State private var isSheetOnScreen = false

    func body(content: Content) -> some View {
        content
            .templateUpdateQuestion(isActive: !isPresented.wrappedValue && !isSheetOnScreen)
            .sheet(isPresented: isPresented, onDismiss: { isSheetOnScreen = false }) {
                sheetContent
                    .onAppear { isSheetOnScreen = true }
                    .interactiveDismissDisabled(activeWorkouts.isEmpty)
                    .presentationDragIndicator(activeWorkouts.isEmpty ? .hidden : .visible)
            }
            .onChange(of: activeWorkouts.first?.id) { expandNewWorkout() }
    }

    @ViewBuilder
    private var sheetContent: some View {
        if let workout = activeWorkouts.first {
            ActiveWorkoutPage(workout: workout, onFinished: { finishedWorkout = $0 })
        } else if let finishedWorkout {
            WorkoutFinishedPage(workout: finishedWorkout, onDone: { self.finishedWorkout = nil })
                .templateUpdateQuestion()
        }
    }

    /// Shown for an expanded running workout and for the success screen. Only the running
    /// workout can be swiped away, which minimizes it.
    private var isPresented: Binding<Bool> {
        Binding(
            get: { (isExpanded && !activeWorkouts.isEmpty) || finishedWorkout != nil },
            set: { if !$0 { isExpanded = false } }
        )
    }

    /// A workout that just started is shown, even if the one before was minimized.
    private func expandNewWorkout() {
        guard !activeWorkouts.isEmpty else { return }
        isExpanded = true
    }
}

extension View {
    /// Shows the running workout over this view (see `ActiveWorkoutPresenter`).
    func activeWorkoutSheet(isExpanded: Binding<Bool>) -> some View {
        modifier(ActiveWorkoutPresenter(isExpanded: isExpanded))
    }
}
