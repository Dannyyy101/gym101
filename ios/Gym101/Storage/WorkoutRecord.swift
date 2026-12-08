import Foundation
import SwiftData

/// A finished workout stored on the device. Only its creator sees it (decision 0031).
@Model
final class WorkoutRecord {
    @Attribute(.unique) var id: UUID
    /// The template the workout was started from. It may have been deleted since.
    var templateID: UUID?
    var name: String
    var startedAt: Date
    var endedAt: Date
    /// The exercises in the order they were trained, each with its completed sets.
    var exercises: [WorkoutExerciseValue]

    // Set by the server, `nil` until the server has the workout.
    var creatorID: UUID?
    var version: Int64?
    var createdAt: Date?
    var updatedAt: Date?

    /// Raw value of `pendingChange`, stored as text so it can be used in predicates.
    var pendingChangeValue: String?
    /// Grows with every local edit (see `SyncedRecord`).
    var localRevision: Int = 0

    init(
        id: UUID,
        templateID: UUID?,
        name: String,
        startedAt: Date,
        endedAt: Date,
        exercises: [WorkoutExerciseValue],
        pendingChange: PendingChange?
    ) {
        self.id = id
        self.templateID = templateID
        self.name = name
        self.startedAt = startedAt
        self.endedAt = endedAt
        self.exercises = exercises
        self.pendingChangeValue = pendingChange?.rawValue
    }
}

extension WorkoutRecord {
    /// Workouts that are not deleted on this device. The `nil` check is needed because the
    /// store compares in SQL, where `NULL != 'delete'` is not true.
    static let visible = #Predicate<WorkoutRecord> {
        $0.pendingChangeValue == nil || $0.pendingChangeValue != "delete"
    }

    var pendingChange: PendingChange? {
        get { pendingChangeValue.flatMap(PendingChange.init(rawValue:)) }
        set { pendingChangeValue = newValue?.rawValue }
    }
}
