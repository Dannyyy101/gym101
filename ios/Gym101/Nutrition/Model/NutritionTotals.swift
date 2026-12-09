/// The nutrients of all food tracked on one day, added up.
struct NutritionTotals {
    let energyKcal: Double
    let fat: Double
    let carbohydrates: Double
    let protein: Double
    /// `nil` if none of the day's foods has a value for it.
    let saturatedFat: Double?
    let sugars: Double?
    let fiber: Double?
    let salt: Double?

    init(entries: [FoodEntryRecord]) {
        energyKcal = entries.reduce(0) { $0 + $1.energyKcal }
        fat = entries.reduce(0) { $0 + $1.fat }
        carbohydrates = entries.reduce(0) { $0 + $1.carbohydrates }
        protein = entries.reduce(0) { $0 + $1.protein }
        saturatedFat = Self.sum(entries.map(\.saturatedFat))
        sugars = Self.sum(entries.map(\.sugars))
        fiber = Self.sum(entries.map(\.fiber))
        salt = Self.sum(entries.map(\.salt))
    }

    private static func sum(_ values: [Double?]) -> Double? {
        let known = values.compactMap { $0 }
        return known.isEmpty ? nil : known.reduce(0, +)
    }
}
