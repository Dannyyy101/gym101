import SwiftUI

extension View {
    /// The pages of the exercises that can be pushed: the list (`ExerciseListRoute`) and one
    /// exercise (`ExerciseRecord`). Applied to the root of a navigation stack.
    func exerciseDestinations() -> some View {
        navigationDestination(for: ExerciseListRoute.self) { _ in
            ExerciseListPage()
        }
        .navigationDestination(for: ExerciseRecord.self) { exercise in
            ExerciseDetailPage(exercise: exercise)
        }
    }
}
