import SwiftData
import SwiftUI

extension View {
    /// Gives a preview an empty in-memory database, the sign-in state, and a sync coordinator.
    @MainActor
    func previewEnvironment() -> some View {
        let container: ModelContainer
        do {
            container = try ModelContainer(
                for: ExerciseRecord.self, WorkoutTemplateRecord.self, WorkoutRecord.self, FoodEntryRecord.self,
                ActiveWorkoutRecord.self, CategoryRecord.self, SyncState.self, LocalAccount.self,
                PlannedTrainingRecord.self, TrainingInvitationRecord.self, EnduranceUploadState.self,
                PostedEnduranceWorkout.self, TemplateUpdateRecord.self,
                configurations: ModelConfiguration(isStoredInMemoryOnly: true)
            )
        } catch {
            fatalError("Failed to create the preview database: \(error)")
        }
        let authSession = AuthSession(modelContainer: container)
        return modelContainer(container)
            .environment(authSession)
            .environment(SyncCoordinator(modelContainer: container, authSession: authSession))
            .environment(TabNavigation())
            .preferredColorScheme(.dark)
    }
}
