import SwiftUI

extension AppTab {
    static var runs: AppTab {
        AppTab(id: "runs", title: "Runs", icon: runsIcon(), page: AnyView(RunsPage()))
    }

    /// Pulse line.
    private static func runsIcon() -> Path {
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
