/// Recovery in three steps (decision 0039).
enum RecoveryLevel {
    /// 67 to 100 %: ready for a hard day.
    case high
    /// 34 to 66 %.
    case medium
    /// 0 to 33 %: take it easy.
    case low

    init(score: Int) {
        switch score {
        case 67...: self = .high
        case 34...: self = .medium
        default: self = .low
        }
    }
}
