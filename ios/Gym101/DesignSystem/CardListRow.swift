import SwiftUI

extension View {
    /// Styles a `List` row as part of a card (see `CardRowBackground`), with the app's row insets
    /// and separator color.
    func cardListRow(_ position: CardRowPosition) -> some View {
        listRowInsets(EdgeInsets(top: 0, leading: 16, bottom: 0, trailing: 16))
            .listRowBackground(CardRowBackground(position: position))
            .listRowSeparatorTint(AppColor.line)
    }
}
