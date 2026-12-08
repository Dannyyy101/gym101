import Foundation
import SwiftData

/// An exercise stored on the device. Enum fields keep the API value as text, so values this
/// app version doesn't know yet survive a sync unchanged.
@Model
final class ExerciseRecord {
    @Attribute(.unique) var id: UUID
    var name: String
    /// The exercise's description (`description` is taken by Swift).
    var details: String?
    var categoryID: UUID
    var trackingTypeValue: String
    var equipmentValue: String
    var unilateral: Bool
    var bodyParts: [BodyPartLoadValue]
    var instructions: String?

    // Set by the server, `nil` until the server has the exercise.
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
        name: String,
        details: String?,
        categoryID: UUID,
        trackingTypeValue: String,
        equipmentValue: String,
        unilateral: Bool,
        bodyParts: [BodyPartLoadValue],
        instructions: String?,
        pendingChange: PendingChange?
    ) {
        self.id = id
        self.name = name
        self.details = details
        self.categoryID = categoryID
        self.trackingTypeValue = trackingTypeValue
        self.equipmentValue = equipmentValue
        self.unilateral = unilateral
        self.bodyParts = bodyParts
        self.instructions = instructions
        self.pendingChangeValue = pendingChange?.rawValue
    }
}

extension ExerciseRecord {
    /// Exercises that are not deleted on this device. The `nil` check is needed because the
    /// store compares in SQL, where `NULL != 'delete'` is not true.
    static let visible = #Predicate<ExerciseRecord> {
        $0.pendingChangeValue == nil || $0.pendingChangeValue != "delete"
    }

    var pendingChange: PendingChange? {
        get { pendingChangeValue.flatMap(PendingChange.init(rawValue:)) }
        set { pendingChangeValue = newValue?.rawValue }
    }

    /// Body part API value → intensity.
    var intensities: [String: Int] {
        Dictionary(bodyParts.map { ($0.bodyPart, $0.intensity) }, uniquingKeysWith: { first, _ in first })
    }
}
