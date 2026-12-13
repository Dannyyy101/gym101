import Foundation

/// Converts runs, rides and swims between the app and the API (decision 0082).
enum EnduranceWorkoutMapping {
    /// The workout as the API stores it: a workout without exercises, with an endurance part.
    static func newWorkout(from workout: EnduranceWorkout) -> Components.Schemas.NewWorkout {
        Components.Schemas.NewWorkout(
            value1: Components.Schemas.WorkoutFields(
                endedAt: workout.interval.end,
                endurance: endurance(of: workout),
                exercises: [],
                name: workout.title,
                startedAt: workout.interval.start
            ),
            value2: .init(id: workout.id.apiValue)
        )
    }

    /// The sport of an endurance part from the API, `nil` for a sport this app doesn't know.
    static func sport(of endurance: Components.Schemas.WorkoutEndurance) -> EnduranceSport? {
        switch endurance.sport.value1 {
        case .running: .run
        case .cycling: .bike
        case .swimming: .swim
        case nil: nil
        }
    }

    private static func endurance(of workout: EnduranceWorkout) -> Components.Schemas.WorkoutEndurance {
        Components.Schemas.WorkoutEndurance(
            distanceMeters: workout.distanceInMeters,
            durationSeconds: Int32(min(workout.duration, workout.interval.duration).rounded(.down)),
            location: workout.location.map { .init(value1: apiLocation($0)) },
            sport: .init(value1: apiSport(workout.sport))
        )
    }

    private static func apiSport(_ sport: EnduranceSport) -> Components.Schemas.EnduranceSport {
        switch sport {
        case .run: .running
        case .bike: .cycling
        case .swim: .swimming
        }
    }

    private static func apiLocation(_ location: EnduranceWorkout.Location) -> Components.Schemas.EnduranceLocation {
        switch location {
        case .indoor: .indoor
        case .outdoor: .outdoor
        case .pool: .pool
        case .openWater: .openWater
        }
    }
}
