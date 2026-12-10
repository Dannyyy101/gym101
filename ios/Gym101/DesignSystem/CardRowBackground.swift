import SwiftUI

/// Where a row sits in a card-style list.
enum CardRowPosition {
    case only, first, middle, last

    static func of(index: Int, count: Int) -> CardRowPosition {
        switch (index == 0, index == count - 1) {
        case (true, true): .only
        case (true, false): .first
        case (false, true): .last
        case (false, false): .middle
        }
    }

    var hasRoundedTop: Bool { self == .only || self == .first }
    var hasRoundedBottom: Bool { self == .only || self == .last }
}

/// Background of one row in a `List`, so that the rows of a section together look like one `.card()`.
struct CardRowBackground: View {
    let position: CardRowPosition

    var body: some View {
        CardRowShape(position: position)
            .fill(AppColor.surface)
    }
}

/// The part of a card's shape that belongs to one row: rounded at the top of the first row and
/// at the bottom of the last one.
struct CardRowShape: Shape {
    let position: CardRowPosition
    private let radius: CGFloat = 22

    func path(in rect: CGRect) -> Path {
        Path(
            roundedRect: rect,
            cornerRadii: RectangleCornerRadii(
                topLeading: position.hasRoundedTop ? radius : 0,
                bottomLeading: position.hasRoundedBottom ? radius : 0,
                bottomTrailing: position.hasRoundedBottom ? radius : 0,
                topTrailing: position.hasRoundedTop ? radius : 0
            ),
            style: .continuous
        )
    }
}
