import SwiftUI

extension RecoveryLevel {
    var color: Color {
        switch self {
        case .high: AppColor.recoveryHigh
        case .medium: AppColor.recoveryMedium
        case .low: AppColor.recoveryLow
        }
    }

    /// What the level means for the day.
    var advice: String {
        switch self {
        case .high: "Your body is ready for a hard day."
        case .medium: "Your body is fairly recovered. Train at a moderate level."
        case .low: "Your body needs rest. Take it easy today."
        }
    }
}
