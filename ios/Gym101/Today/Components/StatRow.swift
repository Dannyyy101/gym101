import SwiftUI

/// A label with its value on the right, and an optional detail below the value.
struct StatRow: View {
    let label: String
    let value: String
    var detail: String?

    var body: some View {
        HStack(alignment: .firstTextBaseline) {
            Text(label)
                .font(AppFont.body)
                .foregroundStyle(AppColor.textMuted)
            Spacer()
            VStack(alignment: .trailing, spacing: 2) {
                Text(value)
                    .font(AppFont.headline.monospacedDigit())
                    .foregroundStyle(AppColor.text)
                if let detail {
                    Text(detail)
                        .font(AppFont.caption)
                        .foregroundStyle(AppColor.textMuted)
                }
            }
        }
    }
}
