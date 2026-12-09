import SwiftUI

/// One search result: name, brand and package size, and the calories per 100 g.
struct FoodSearchRow: View {
    let food: Components.Schemas.Food

    var body: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                Text(food.name)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(AppColor.text)
                    .lineLimit(2)
                if let detail {
                    Text(detail)
                        .font(.system(size: 12))
                        .foregroundStyle(AppColor.textMuted)
                        .lineLimit(1)
                }
            }
            Spacer(minLength: 8)
            VStack(alignment: .trailing, spacing: 2) {
                Text(AmountFormat.whole(food.energyKcal))
                    .font(.system(size: 15, weight: .semibold).monospacedDigit())
                    .foregroundStyle(AppColor.text)
                Text("kcal / 100 g")
                    .font(.system(size: 12))
                    .foregroundStyle(AppColor.textMuted)
            }
        }
        .contentShape(Rectangle())
    }

    private var detail: String? {
        let parts = [food.brand, food.quantity].compactMap { $0 }.filter { !$0.isEmpty }
        return parts.isEmpty ? nil : parts.joined(separator: " · ")
    }
}
