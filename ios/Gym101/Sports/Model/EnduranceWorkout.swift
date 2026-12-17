import Foundation

/// A finished run, ride or swim from Apple Health (decision 0081).
struct EnduranceWorkout: Identifiable, Hashable {
    /// Where the workout took place, as the Workout app records it.
    enum Location: Hashable {
        case indoor, outdoor, pool, openWater
    }

    /// The UUID of the workout in Apple Health.
    let id: UUID
    let sport: EnduranceSport
    let location: Location?
    let interval: DateInterval
    /// The time the workout ran, without pauses.
    let duration: TimeInterval
    /// `nil` if the workout has no distance, e.g. an indoor ride without a sensor.
    let distanceInMeters: Double?

    /// The day the workout started on.
    var day: CalendarDay {
        CalendarDay(date: interval.start)
    }
}
