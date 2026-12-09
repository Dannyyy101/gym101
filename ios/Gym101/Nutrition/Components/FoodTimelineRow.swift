import SwiftUI

/// One tracked food: time, name with amount, and calories.
struct FoodTimelineRow: View {
    let entry: FoodEntryRecord

    var body: some View {
        HStack(spacing: 12) {
            Text(entry.eatenAt.formatted(date: .omitted, time: .shortened))
                .font(.system(size: 12).monospacedDigit())
                .foregroundStyle(AppColor.textMuted)
                .frame(width: 52, alignment: .leading)
            Circle()
                .fill(AppColor.accent)
                .frame(width: 8, height: 8)
            VStack(alignment: .leading, spacing: 2) {
                Text(entry.name)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(AppColor.text)
                    .lineLimit(1)
                Text(AmountFormat.grams(entry.amountGrams))
                    .font(.system(size: 12))
                    .foregroundStyle(AppColor.textMuted)
            }
            Spacer(minLength: 8)
            Text("\(AmountFormat.whole(entry.energyKcal)) kcal")
                .font(.system(size: 15, weight: .semibold).monospacedDigit())
                .foregroundStyle(AppColor.text)
        }
        .accessibilityElement(children: .combine)
    }
}
