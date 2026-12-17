import SwiftData

/// The data stored on this device, which belongs to one account (decision 0022).
@MainActor
enum LocalData {
    /// Makes `userID` the owner of the local data. Data of another account is deleted first;
    /// data without an owner (from before sign-in existed) is taken over.
    static func bind(to userID: String, in context: ModelContext) throws {
        let owner = try context.fetch(FetchDescriptor<LocalAccount>()).first
        if owner?.userID == userID {
            return
        }
        if owner != nil {
            try erase(in: context)
        }
        context.insert(LocalAccount(userID: userID))
        try context.save()
    }

    /// Deletes everything stored on this device, including the sync positions and the owner.
    static func erase(in context: ModelContext) throws {
        try context.delete(model: ExerciseRecord.self)
        try context.delete(model: WorkoutTemplateRecord.self)
        try context.delete(model: WorkoutRecord.self)
        try context.delete(model: FoodEntryRecord.self)
        try context.delete(model: PlannedTrainingRecord.self)
        try context.delete(model: TrainingInvitationRecord.self)
        try context.delete(model: ActiveWorkoutRecord.self)
        try context.delete(model: TemplateUpdateRecord.self)
        try context.delete(model: CategoryRecord.self)
        try context.delete(model: SyncState.self)
        try context.delete(model: EnduranceUploadState.self)
        try context.delete(model: PostedEnduranceWorkout.self)
        try context.delete(model: LocalAccount.self)
        try context.save()
    }
}
