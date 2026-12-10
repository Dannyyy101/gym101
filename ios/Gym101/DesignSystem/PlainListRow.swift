import SwiftUI

extension View {
    /// A `List` row without insets and background, for content that brings its own card.
    func plainListRow() -> some View {
        listRowInsets(EdgeInsets())
            .listRowBackground(Color.clear)
            .listRowSeparator(.hidden)
    }
}
