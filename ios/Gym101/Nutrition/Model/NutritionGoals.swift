/// What the daily overview measures a day against (decision 0046). One place for all goals, until
/// the user can set their own.
enum NutritionGoals {
    static let calories = 3000.0

    /// Share of the calories each macronutrient should provide.
    private static let carbohydrateShare = 0.5
    private static let proteinShare = 0.2
    private static let fatShare = 0.3

    /// Energy per gram.
    private static let kcalPerGramOfCarbohydrates = 4.0
    private static let kcalPerGramOfProtein = 4.0
    private static let kcalPerGramOfFat = 9.0

    static let carbohydrates = calories * carbohydrateShare / kcalPerGramOfCarbohydrates
    static let protein = calories * proteinShare / kcalPerGramOfProtein
    static let fat = calories * fatShare / kcalPerGramOfFat
}
