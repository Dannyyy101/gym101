import HealthKit

/// A stage of a night, as Apple Health records it.
enum SleepStage: CaseIterable {
    case awake
    case rem
    case core
    case deep
    /// Asleep, without a stage (e.g. from apps or older watches).
    case asleep
    case inBed

    /// The stage of a sleep analysis value, `nil` for values this app doesn't know.
    init?(value: Int) {
        switch HKCategoryValueSleepAnalysis(rawValue: value) {
        case .awake: self = .awake
        case .asleepREM: self = .rem
        case .asleepCore: self = .core
        case .asleepDeep: self = .deep
        case .asleepUnspecified: self = .asleep
        case .inBed: self = .inBed
        default: return nil
        }
    }

    var isAsleep: Bool {
        switch self {
        case .rem, .core, .deep, .asleep: true
        case .awake, .inBed: false
        }
    }
}
