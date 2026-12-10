import Foundation
import SwiftData

/// A training planned on a day, once or repeating, stored on the device. Only its creator and the
/// friends they invite see it (decision 0063).
@Model
final class PlannedTrainingRecord {
    @Attribute(.unique) var id: UUID
    /// The `TrainingSchedule` as JSON: SwiftData can't store its nested optional values itself.
    var scheduleData: Data
    /// The series this one continues, see `PlannedTrainingStore`.
    var continuesID: UUID?
    /// Plans are pushed in this order, so a series exists on the server before its continuation.
    var storedAt: Date = Date.now

    // Set by the server, `nil` until the server has the planned training.
    var creatorID: UUID?
    var version: Int64?
    var createdAt: Date?
    var updatedAt: Date?

    /// Raw value of `pendingChange`, stored as text so it can be used in predicates.
    var pendingChangeValue: String?
    /// Grows with every local edit (see `SyncedRecord`).
    var localRevision: Int = 0

    init(id: UUID, scheduleData: Data, continuesID: UUID?, pendingChange: PendingChange?) {
        self.id = id
        self.scheduleData = scheduleData
        self.continuesID = continuesID
        self.pendingChangeValue = pendingChange?.rawValue
    }
}

extension PlannedTrainingRecord {
    /// Planned trainings that are not deleted on this device. The `nil` check is needed because
    /// the store compares in SQL, where `NULL != 'delete'` is not true.
    static let visible = #Predicate<PlannedTrainingRecord> {
        $0.pendingChangeValue == nil || $0.pendingChangeValue != "delete"
    }

    var pendingChange: PendingChange? {
        get { pendingChangeValue.flatMap(PendingChange.init(rawValue:)) }
        set { pendingChangeValue = newValue?.rawValue }
    }

    /// `nil` if the stored data can't be read.
    var schedule: TrainingSchedule? {
        try? JSONDecoder().decode(TrainingSchedule.self, from: scheduleData)
    }
}
