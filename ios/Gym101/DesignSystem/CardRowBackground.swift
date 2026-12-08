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
        ZStack {
            CardRowShape(position: position, isOutline: false)
                .fill(AppColor.surface)
            CardRowShape(position: position, isOutline: true)
                .stroke(AppColor.line, lineWidth: 1)
        }
    }
}

/// The part of a card's shape that belongs to one row. As an outline it leaves out the edges
/// between rows, where the list draws its separators.
struct CardRowShape: Shape {
    let position: CardRowPosition
    let isOutline: Bool
    private let radius: CGFloat = 22

    func path(in rect: CGRect) -> Path {
        let left = rect.minX + 0.5
        let right = rect.maxX - 0.5
        let top = position.hasRoundedTop ? rect.minY + 0.5 : rect.minY
        let bottom = position.hasRoundedBottom ? rect.maxY - 0.5 : rect.maxY

        var path = Path()
        path.move(to: CGPoint(x: left, y: rect.midY))
        if position.hasRoundedTop {
            path.addArc(tangent1End: CGPoint(x: left, y: top), tangent2End: CGPoint(x: right, y: top), radius: radius)
            path.addArc(tangent1End: CGPoint(x: right, y: top), tangent2End: CGPoint(x: right, y: bottom), radius: radius)
        } else {
            path.addLine(to: CGPoint(x: left, y: top))
            connect(&path, to: CGPoint(x: right, y: top))
        }
        if position.hasRoundedBottom {
            path.addArc(tangent1End: CGPoint(x: right, y: bottom), tangent2End: CGPoint(x: left, y: bottom), radius: radius)
            path.addArc(tangent1End: CGPoint(x: left, y: bottom), tangent2End: CGPoint(x: left, y: top), radius: radius)
        } else {
            path.addLine(to: CGPoint(x: right, y: bottom))
            connect(&path, to: CGPoint(x: left, y: bottom))
        }
        path.addLine(to: CGPoint(x: left, y: rect.midY))
        if !isOutline {
            path.closeSubpath()
        }
        return path
    }

    /// A straight edge between rows: drawn for the fill, skipped for the outline.
    private func connect(_ path: inout Path, to point: CGPoint) {
        if isOutline {
            path.move(to: point)
        } else {
            path.addLine(to: point)
        }
    }
}
