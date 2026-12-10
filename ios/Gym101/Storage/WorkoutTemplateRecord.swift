import Foundation
import SwiftData

/// A workout template stored on the device. Only its creator sees it (decision 0026).
@Model
final class WorkoutTemplateRecord {
    @Attribute(.unique) var id: UUID
    var name: String
    /// The exercises in the order they are trained.
    var exercises: [TemplateExerciseValue]
    /// For a copy of a friend's template: the template it was first copied from, see
    /// `TemplateOrigin`.
    var originID: UUID?

    // Set by the server, `nil` until the server has the template.
    var creatorID: UUID?
    var version: Int64?
    var createdAt: Date?
    var updatedAt: Date?

    /// Raw value of `pendingChange`, stored as text so it can be used in predicates.
    var pendingChangeValue: String?
    /// Grows with every local edit (see `SyncedRecord`).
    var localRevision: Int = 0

    init(id: UUID, name: String, exercises: [TemplateExerciseValue], pendingChange: PendingChange?) {
        self.id = id
        self.name = name
        self.exercises = exercises
        self.pendingChangeValue = pendingChange?.rawValue
    }
}

extension WorkoutTemplateRecord {
    /// Templates that are not deleted on this device. The `nil` check is needed because the
    /// store compares in SQL, where `NULL != 'delete'` is not true.
    static let visible = #Predicate<WorkoutTemplateRecord> {
        $0.pendingChangeValue == nil || $0.pendingChangeValue != "delete"
    }

    var pendingChange: PendingChange? {
        get { pendingChangeValue.flatMap(PendingChange.init(rawValue:)) }
        set { pendingChangeValue = newValue?.rawValue }
    }
}
