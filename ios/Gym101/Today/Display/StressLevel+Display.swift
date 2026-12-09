import SwiftUI

extension StressLevel {
    /// Traffic-light colors, reversed from recovery: low stress is green.
    var color: Color {
        switch self {
        case .low: AppColor.recoveryHigh
        case .medium: AppColor.recoveryMedium
        case .high: AppColor.recoveryLow
        }
    }

    var title: String {
        switch self {
        case .low: "Low"
        case .medium: "Medium"
        case .high: "High"
        }
    }
}
