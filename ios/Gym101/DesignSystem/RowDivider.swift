import SwiftUI

/// Thin line between rows of a card.
struct RowDivider: View {
    var body: some View {
        Rectangle()
            .fill(AppColor.line)
            .frame(height: 1)
    }
}
