import SwiftUI

extension VitalStatus {
    var title: String {
        switch self {
        case .low: "Low"
        case .normal: "Normal"
        case .high: "High"
        }
    }

    var color: Color {
        switch self {
        case .normal: AppColor.recoveryHigh
        case .low, .high: AppColor.recoveryMedium
        }
    }

    var systemImage: String {
        switch self {
        case .low: "arrow.down.circle.fill"
        case .normal: "checkmark.circle.fill"
        case .high: "arrow.up.circle.fill"
        }
    }
}
