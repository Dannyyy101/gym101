import SwiftUI

extension View {
    /// The rounded field a value of the set table sits in.
    func setCell() -> some View {
        frame(maxWidth: .infinity, minHeight: 44)
            .background(AppColor.line, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
    }
}
