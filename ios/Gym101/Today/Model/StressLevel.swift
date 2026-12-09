/// Stress in three steps (decision 0044).
enum StressLevel: CaseIterable {
    /// 0 to 33.
    case low
    /// 34 to 66.
    case medium
    /// 67 to 100.
    case high

    init(score: Int) {
        switch score {
        case 67...: self = .high
        case 34...: self = .medium
        default: self = .low
        }
    }
}
