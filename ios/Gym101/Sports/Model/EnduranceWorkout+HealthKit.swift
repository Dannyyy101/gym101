import HealthKit

extension EnduranceWorkout {
    /// The runs, rides and swims among the samples. Other samples and activities are left out.
    static func workouts(from samples: [HKSample]) -> [EnduranceWorkout] {
        samples.compactMap { sample in
            guard let workout = sample as? HKWorkout else { return nil }
            return EnduranceWorkout(workout)
        }
    }

    /// `nil` if the workout isn't a run, ride or swim.
    init?(_ workout: HKWorkout) {
        guard let sport = EnduranceSport(activityType: workout.workoutActivityType) else { return nil }
        self.init(
            id: workout.uuid,
            sport: sport,
            location: Self.location(of: workout),
            interval: DateInterval(start: workout.startDate, end: max(workout.startDate, workout.endDate)),
            duration: workout.duration,
            distanceInMeters: workout.statistics(for: sport.distanceType)?.sumQuantity()?.doubleValue(for: .meter())
        )
    }

    /// Swims store the pool or open water; other workouts whether they were indoors.
    private static func location(of workout: HKWorkout) -> Location? {
        if let swimming = workout.metadata?[HKMetadataKeySwimmingLocationType] as? NSNumber {
            return switch HKWorkoutSwimmingLocationType(rawValue: swimming.intValue) {
            case .pool: .pool
            case .openWater: .openWater
            default: nil
            }
        }
        guard let isIndoor = workout.metadata?[HKMetadataKeyIndoorWorkout] as? Bool else { return nil }
        return isIndoor ? .indoor : .outdoor
    }
}
