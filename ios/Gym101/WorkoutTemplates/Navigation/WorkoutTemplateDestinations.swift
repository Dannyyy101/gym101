import SwiftUI

extension View {
    /// The pages of the workout templates that can be pushed: the list
    /// (`WorkoutTemplateListRoute`) and one template (`WorkoutTemplateRecord`). Applied to the
    /// root of a navigation stack.
    func workoutTemplateDestinations() -> some View {
        navigationDestination(for: WorkoutTemplateListRoute.self) { _ in
            WorkoutTemplateListPage()
        }
        .navigationDestination(for: WorkoutTemplateRecord.self) { template in
            WorkoutTemplateDetailPage(template: template)
        }
    }
}
