import SwiftUI

extension AppTab {
    static var today: AppTab {
        AppTab(id: "today", title: "Today", icon: todayIcon(), page: AnyView(TodayPage()))
    }

    /// House.
    private static func todayIcon() -> Path {
        var path = Path()
        path.move(to: CGPoint(x: 3, y: 11))
        path.addLine(to: CGPoint(x: 12, y: 4))
        path.addLine(to: CGPoint(x: 21, y: 11))
        path.addLine(to: CGPoint(x: 21, y: 20))
        path.addArc(tangent1End: CGPoint(x: 21, y: 21), tangent2End: CGPoint(x: 20, y: 21), radius: 1)
        path.addLine(to: CGPoint(x: 15, y: 21))
        path.addLine(to: CGPoint(x: 15, y: 15))
        path.addLine(to: CGPoint(x: 9, y: 15))
        path.addLine(to: CGPoint(x: 9, y: 21))
        path.addLine(to: CGPoint(x: 4, y: 21))
        path.addArc(tangent1End: CGPoint(x: 3, y: 21), tangent2End: CGPoint(x: 3, y: 20), radius: 1)
        path.closeSubpath()
        return path
    }
}
