import Foundation

/// Turns a food and an amount into the entry that is tracked.
enum FoodEntryFactory {
    /// A new entry for the next sync. The food's values per 100 g are scaled to `amountGrams`.
    static func makeEntry(
        of food: Components.Schemas.Food, amountGrams: Double, eatenAt: Date
    ) -> FoodEntryRecord? {
        guard let foodID = UUID(uuidString: food.id) else { return nil }
        let factor = amountGrams / 100
        let record = FoodEntryRecord(
            id: UUID(),
            foodID: foodID,
            name: food.name,
            amountGrams: amountGrams,
            eatenAt: eatenAt,
            energyKcal: food.energyKcal * factor,
            fat: food.fat * factor,
            carbohydrates: food.carbohydrates * factor,
            protein: food.protein * factor,
            saturatedFat: food.saturatedFat.map { $0 * factor },
            sugars: food.sugars.map { $0 * factor },
            fiber: food.fiber.map { $0 * factor },
            salt: food.salt.map { $0 * factor },
            pendingChange: .create
        )
        record.localRevision += 1
        return record
    }
}
