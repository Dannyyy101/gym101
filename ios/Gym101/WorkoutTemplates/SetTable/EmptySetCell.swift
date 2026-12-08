import SwiftUI

/// An empty space the size of a set cell, so the columns of the set table stay aligned, e.g.
/// instead of the rest on the left row of a set tracked per side.
struct EmptySetCell: View {
    var body: some View {
        Color.clear
            .frame(maxWidth: .infinity, minHeight: 44)
            .accessibilityHidden(true)
    }
}
