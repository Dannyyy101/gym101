import SwiftUI

/// The calories of the day against the daily goal.
struct CaloriesCard: View {
    let energyKcal: Double

    var body: some View {
        HStack(spacing: 16) {
            ScoreRing(progress: energyKcal / NutritionGoals.calories, color: AppColor.accent, lineWidth: 7) {
                Text("\(Int((energyKcal / NutritionGoals.calories * 100).rounded()))%")
                    .font(.system(size: 18, weight: .bold).monospacedDigit())
                    .foregroundStyle(AppColor.text)
                    .minimumScaleFactor(0.6)
                    .lineLimit(1)
                    .padding(.horizontal, 10)
            }
            .frame(width: 84, height: 84)
            VStack(alignment: .leading, spacing: 2) {
                SectionLabel("Calories")
                HStack(alignment: .firstTextBaseline, spacing: 6) {
                    Text(AmountFormat.whole(energyKcal))
                        .font(.system(size: 28, weight: .bold).monospacedDigit())
                        .foregroundStyle(AppColor.text)
                    Text("of \(AmountFormat.whole(NutritionGoals.calories)) kcal")
                        .font(.system(size: 13, weight: .medium))
                        .foregroundStyle(AppColor.textMuted)
                }
                Text(remainingText)
                    .font(.system(size: 13))
                    .foregroundStyle(AppColor.textMuted)
            }
            Spacer(minLength: 0)
        }
        .card()
        .accessibilityElement(children: .combine)
    }

    private var remainingText: String {
        let remaining = NutritionGoals.calories - energyKcal
        let amount = AmountFormat.whole(abs(remaining))
        return remaining >= 0 ? "\(amount) kcal left" : "\(amount) kcal over"
    }
}
