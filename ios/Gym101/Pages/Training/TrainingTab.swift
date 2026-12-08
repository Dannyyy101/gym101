import SwiftUI

extension AppTab {
    static var training: AppTab {
        AppTab(id: "training", title: "Training", icon: trainingIcon(), page: AnyView(TrainingPage()))
    }

    /// Dumbbell.
    private static func trainingIcon() -> Path {
        var path = Path()
        path.move(to: CGPoint(x: 6, y: 12))
        path.addLine(to: CGPoint(x: 18, y: 12))
        path.move(to: CGPoint(x: 6, y: 6))
        path.addLine(to: CGPoint(x: 6, y: 18))
        path.move(to: CGPoint(x: 18, y: 6))
        path.addLine(to: CGPoint(x: 18, y: 18))
        path.move(to: CGPoint(x: 3, y: 9))
        path.addLine(to: CGPoint(x: 3, y: 15))
        path.move(to: CGPoint(x: 21, y: 9))
        path.addLine(to: CGPoint(x: 21, y: 15))
        return path
    }
}
