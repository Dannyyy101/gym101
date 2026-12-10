import Foundation
import SwiftData

/// Saves changes of tracked food made in the app and marks them for the next sync.
@MainActor
enum FoodEntryStore {
    static func update(_ record: FoodEntryRecord, amountGrams: Double, eatenAt: Date, in context: ModelContext) throws {
        scale(record, toGrams: amountGrams)
        record.eatenAt = eatenAt
        if record.pendingChange != .create {
            record.pendingChange = .update
        }
        record.localRevision += 1
        try context.save()
    }

    /// Hides the entry right away; the sync deletes it on the server and then on the device.
    static func delete(_ record: FoodEntryRecord, in context: ModelContext) throws {
        record.pendingChange = .delete
        record.localRevision += 1
        try context.save()
    }

    /// Scales the totals from the entry itself, so it keeps the values it was tracked with.
    private static func scale(_ record: FoodEntryRecord, toGrams amountGrams: Double) {
        let factor = amountGrams / record.amountGrams
        record.amountGrams = amountGrams
        record.energyKcal *= factor
        record.fat *= factor
        record.carbohydrates *= factor
        record.protein *= factor
        record.saturatedFat = record.saturatedFat.map { $0 * factor }
        record.sugars = record.sugars.map { $0 * factor }
        record.fiber = record.fiber.map { $0 * factor }
        record.salt = record.salt.map { $0 * factor }
    }
}
