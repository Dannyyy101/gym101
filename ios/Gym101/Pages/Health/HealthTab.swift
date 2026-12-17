import SwiftUI

extension AppTab {
    static var health: AppTab {
        AppTab(id: "health", title: "Health", icon: healthIcon(), page: AnyView(HealthPage()))
    }

    /// Pulse line.
    private static func healthIcon() -> Path {
        var path = Path()
        path.move(to: CGPoint(x: 3, y: 12))
        path.addLine(to: CGPoint(x: 7, y: 12))
        path.addLine(to: CGPoint(x: 10, y: 4))
        path.addLine(to: CGPoint(x: 14, y: 20))
        path.addLine(to: CGPoint(x: 17, y: 12))
        path.addLine(to: CGPoint(x: 21, y: 12))
        return path
    }
}
