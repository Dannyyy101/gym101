import SwiftUI

/// Carbohydrates, protein, and fat of the day as three rings against their goals.
struct MacrosCard: View {
    let totals: NutritionTotals

    var body: some View {
        HStack(spacing: 8) {
            RingTile(
                title: "Carbs",
                value: AmountFormat.grams(totals.carbohydrates),
                progress: totals.carbohydrates / NutritionGoals.carbohydrates,
                color: AppColor.carbohydrates
            )
            RingTile(
                title: "Protein",
                value: AmountFormat.grams(totals.protein),
                progress: totals.protein / NutritionGoals.protein,
                color: AppColor.protein
            )
            RingTile(
                title: "Fat",
                value: AmountFormat.grams(totals.fat),
                progress: totals.fat / NutritionGoals.fat,
                color: AppColor.fat
            )
        }
        .card()
    }
}
