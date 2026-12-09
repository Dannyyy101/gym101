import Foundation

/// Converts between stored food entries and the API types.
enum FoodEntryMapping {
    /// The editable fields of a stored entry, as sent to the server.
    static func fields(of record: FoodEntryRecord) -> Components.Schemas.FoodEntryFields {
        Components.Schemas.FoodEntryFields(
            amountGrams: record.amountGrams,
            carbohydrates: record.carbohydrates,
            eatenAt: record.eatenAt,
            energyKcal: record.energyKcal,
            fat: record.fat,
            fiber: record.fiber,
            foodId: record.foodID.apiValue,
            name: record.name,
            protein: record.protein,
            salt: record.salt,
            saturatedFat: record.saturatedFat,
            sugars: record.sugars
        )
    }

    /// A new stored entry from the server's version. `nil` if the server sent an invalid id.
    static func makeRecord(from entry: Components.Schemas.FoodEntry) -> FoodEntryRecord? {
        guard let id = UUID(uuidString: entry.value2.id), let foodID = UUID(uuidString: entry.value1.foodId) else {
            return nil
        }
        let record = FoodEntryRecord(
            id: id, foodID: foodID, name: "", amountGrams: 0, eatenAt: .now, energyKcal: 0, fat: 0,
            carbohydrates: 0, protein: 0, saturatedFat: nil, sugars: nil, fiber: nil, salt: nil, pendingChange: nil
        )
        apply(entry, to: record)
        return record
    }

    /// Overwrites a stored entry with the server's version.
    static func apply(_ entry: Components.Schemas.FoodEntry, to record: FoodEntryRecord) {
        let fields = entry.value1
        record.foodID = UUID(uuidString: fields.foodId) ?? record.foodID
        record.name = fields.name
        record.amountGrams = fields.amountGrams
        record.eatenAt = fields.eatenAt
        record.energyKcal = fields.energyKcal
        record.fat = fields.fat
        record.carbohydrates = fields.carbohydrates
        record.protein = fields.protein
        record.saturatedFat = fields.saturatedFat
        record.sugars = fields.sugars
        record.fiber = fields.fiber
        record.salt = fields.salt
        applyServerFields(entry, to: record)
    }

    /// Takes over the fields only the server sets.
    static func applyServerFields(_ entry: Components.Schemas.FoodEntry, to record: FoodEntryRecord) {
        record.creatorID = UUID(uuidString: entry.value2.creatorId)
        record.version = entry.value2.version
        record.createdAt = entry.value2.createdAt
        record.updatedAt = entry.value2.updatedAt
    }
}
