import SwiftUI

extension AppTab {
    static var feed: AppTab {
        AppTab(id: "feed", title: "Feed", icon: feedIcon(), page: AnyView(FeedPage()))
    }

    /// A post: a card with lines of text.
    private static func feedIcon() -> Path {
        var path = Path()
        path.addRoundedRect(in: CGRect(x: 4, y: 3, width: 16, height: 18), cornerSize: CGSize(width: 3, height: 3))
        path.move(to: CGPoint(x: 8, y: 8))
        path.addLine(to: CGPoint(x: 16, y: 8))
        path.move(to: CGPoint(x: 8, y: 12))
        path.addLine(to: CGPoint(x: 16, y: 12))
        path.move(to: CGPoint(x: 8, y: 16))
        path.addLine(to: CGPoint(x: 12, y: 16))
        return path
    }
}
