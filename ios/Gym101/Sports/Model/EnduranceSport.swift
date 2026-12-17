import HealthKit

/// A sport recorded in Apple's Workout app and read from Apple Health (decision 0081).
enum EnduranceSport: CaseIterable, Hashable {
    case run
    case bike
    case swim

    /// The sport of an Apple Health workout, `nil` for other activities.
    init?(activityType: HKWorkoutActivityType) {
        guard let sport = Self.allCases.first(where: { $0.activityType == activityType }) else { return nil }
        self = sport
    }

    /// The activity Apple Health stores the workouts of this sport as.
    var activityType: HKWorkoutActivityType {
        switch self {
        case .run: .running
        case .bike: .cycling
        case .swim: .swimming
        }
    }

    /// The distance type the workouts of this sport measure.
    var distanceType: HKQuantityType {
        switch self {
        case .run: HKQuantityType(.distanceWalkingRunning)
        case .bike: HKQuantityType(.distanceCycling)
        case .swim: HKQuantityType(.distanceSwimming)
        }
    }
}
