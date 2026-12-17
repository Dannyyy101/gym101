import SwiftUI

/// One body weight in the list: the weight and when it was recorded.
struct WeightRow: View {
    let entry: WeightEntry

    var body: some View {
        HStack {
            Text("\(WeightFormat.kilograms(entry.kilograms)) kg")
                .font(AppFont.bodyStrong.monospacedDigit())
                .foregroundStyle(AppColor.text)
            Spacer()
            Text(WeightFormat.dayAndTime(entry.date))
                .font(AppFont.subheadline)
                .foregroundStyle(AppColor.textMuted)
        }
        .padding(.vertical, 12)
    }
}
