import SwiftUI

extension SleepStage {
    /// Stages shown on the sleep page, from top to bottom like in Apple Health.
    static let shown: [SleepStage] = [.awake, .rem, .core, .deep]

    var name: String {
        switch self {
        case .awake: "Awake"
        case .rem: "REM"
        case .core: "Core"
        case .deep: "Deep"
        case .asleep: "Asleep"
        case .inBed: "In Bed"
        }
    }

    var color: Color {
        switch self {
        case .awake: AppColor.textMuted
        case .rem: AppColor.accentSecondary
        case .core, .asleep: AppColor.accent.opacity(0.4)
        case .deep: AppColor.accent
        case .inBed: AppColor.line
        }
    }
}
