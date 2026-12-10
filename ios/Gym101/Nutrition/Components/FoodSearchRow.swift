import SwiftUI

/// One search result: name, brand and package size, and the calories per 100 g.
struct FoodSearchRow: View {
    let food: Components.Schemas.Food

    var body: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                Text(food.name)
                    .font(AppFont.bodyStrong)
                    .foregroundStyle(AppColor.text)
                    .lineLimit(2)
                if let detail {
                    Text(detail)
                        .font(AppFont.caption)
                        .foregroundStyle(AppColor.textMuted)
                        .lineLimit(1)
                }
            }
            Spacer(minLength: 8)
            VStack(alignment: .trailing, spacing: 2) {
                Text(AmountFormat.whole(food.energyKcal))
                    .font(AppFont.bodyStrong.monospacedDigit())
                    .foregroundStyle(AppColor.text)
                Text("kcal / 100 g")
                    .font(AppFont.caption)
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
