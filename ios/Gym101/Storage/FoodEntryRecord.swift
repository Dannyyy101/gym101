import Foundation
import SwiftData

/// A food the user tracked, stored on the device (decision 0046). The nutrient values are totals
/// for `amountGrams`, so the entry works offline and does not change when the food data does.
@Model
final class FoodEntryRecord {
    @Attribute(.unique) var id: UUID
    /// The tracked food. It may have been removed from the food data since.
    var foodID: UUID
    var name: String
    var amountGrams: Double
    var eatenAt: Date
    var energyKcal: Double
    var fat: Double
    var carbohydrates: Double
    var protein: Double
    var saturatedFat: Double?
    var sugars: Double?
    var fiber: Double?
    var salt: Double?

    // Set by the server, `nil` until the server has the entry.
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
        foodID: UUID,
        name: String,
        amountGrams: Double,
        eatenAt: Date,
        energyKcal: Double,
        fat: Double,
        carbohydrates: Double,
        protein: Double,
        saturatedFat: Double?,
        sugars: Double?,
        fiber: Double?,
        salt: Double?,
        pendingChange: PendingChange?
    ) {
        self.id = id
        self.foodID = foodID
        self.name = name
        self.amountGrams = amountGrams
        self.eatenAt = eatenAt
        self.energyKcal = energyKcal
        self.fat = fat
        self.carbohydrates = carbohydrates
        self.protein = protein
        self.saturatedFat = saturatedFat
        self.sugars = sugars
        self.fiber = fiber
        self.salt = salt
        self.pendingChangeValue = pendingChange?.rawValue
    }
}

extension FoodEntryRecord {
    /// Entries that are not deleted on this device. The `nil` check is needed because the
    /// store compares in SQL, where `NULL != 'delete'` is not true.
    static let visible = #Predicate<FoodEntryRecord> {
        $0.pendingChangeValue == nil || $0.pendingChangeValue != "delete"
    }

    var pendingChange: PendingChange? {
        get { pendingChangeValue.flatMap(PendingChange.init(rawValue:)) }
        set { pendingChangeValue = newValue?.rawValue }
    }
}
