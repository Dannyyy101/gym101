import SwiftUI

/// The number of a set in a circle, at the start of a row of the set table.
struct SetNumberBadge: View {
    let number: Int

    var body: some View {
        Text("\(number)")
            .font(.system(size: 15, weight: .semibold))
            .foregroundStyle(AppColor.text)
            .frame(width: SetTableLayout.numberWidth, height: SetTableLayout.numberWidth)
            .background(AppColor.line, in: Circle())
    }
}
