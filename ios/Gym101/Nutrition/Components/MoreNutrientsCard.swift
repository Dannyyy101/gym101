import SwiftUI

/// The nutrients besides the calories and macros, added up over the day.
struct MoreNutrientsCard: View {
    let totals: NutritionTotals

    var body: some View {
        VStack(spacing: 12) {
            StatRow(label: "Sugar", value: AmountFormat.grams(totals.sugars))
            RowDivider()
            StatRow(label: "Fiber", value: AmountFormat.grams(totals.fiber))
            RowDivider()
            StatRow(label: "Saturated fat", value: AmountFormat.grams(totals.saturatedFat))
            RowDivider()
            StatRow(label: "Salt", value: AmountFormat.grams(totals.salt))
        }
        .card()
    }
}
