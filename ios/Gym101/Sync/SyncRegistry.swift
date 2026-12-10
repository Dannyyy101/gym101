/// The record types that take part in the sync.
enum SyncRegistry {
    static let recordTypes: [any SyncedRecord.Type] = [
        ExerciseRecord.self,
        WorkoutTemplateRecord.self,
        WorkoutRecord.self,
        FoodEntryRecord.self,
        PlannedTrainingRecord.self,
    ]

    /// The entity types this app version knows.
    static var entityTypes: [String] {
        recordTypes.map { $0.entityType }
    }

    /// The record type of an entity type, `nil` if this app version doesn't know it.
    static func recordType(for entityType: String) -> (any SyncedRecord.Type)? {
        recordTypes.first { $0.entityType == entityType }
    }
}
