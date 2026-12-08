import SwiftUI

extension AppTab {
    static var nutrition: AppTab {
        AppTab(id: "nutrition", title: "Nutrition", icon: nutritionIcon(), page: AnyView(NutritionPage()))
    }

    /// Fork and knife.
    private static func nutritionIcon() -> Path {
        var path = Path()
        path.move(to: CGPoint(x: 6, y: 3))
        path.addLine(to: CGPoint(x: 6, y: 11))
        path.addArc(center: CGPoint(x: 9, y: 11), radius: 3, startAngle: .degrees(180), endAngle: .degrees(0), clockwise: true)
        path.addLine(to: CGPoint(x: 12, y: 3))
        path.move(to: CGPoint(x: 9, y: 3))
        path.addLine(to: CGPoint(x: 9, y: 21))
        path.move(to: CGPoint(x: 17, y: 3))
        path.addCurve(to: CGPoint(x: 17, y: 11), control1: CGPoint(x: 15, y: 5), control2: CGPoint(x: 15, y: 9))
        path.addLine(to: CGPoint(x: 17, y: 21))
        return path
    }
}
