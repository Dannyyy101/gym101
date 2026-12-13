import Foundation

/// The workouts of one sport in the week of a day, Monday to Sunday.
struct EnduranceWeek {
    let days: [CalendarDay]
    let workouts: [EnduranceWorkout]

    /// The week that contains `day`, with the workouts of `all` that started in it.
    init(containing day: CalendarDay, from all: [EnduranceWorkout]) {
        let monday = day.adding(days: 1 - day.weekday)
        let days = (0..<7).map { monday.adding(days: $0) }
        self.days = days
        workouts = all.filter { days.contains($0.day) }
    }

    /// The distance of all workouts.
    var distanceInMeters: Double {
        workouts.compactMap(\.distanceInMeters).reduce(0, +)
    }

    /// The time of all workouts, without pauses.
    var duration: TimeInterval {
        workouts.map(\.duration).reduce(0, +)
    }

    /// The distance of the workouts of one day.
    func distanceInMeters(on day: CalendarDay) -> Double {
        workouts.filter { $0.day == day }.compactMap(\.distanceInMeters).reduce(0, +)
    }

    /// Time and distance of the workouts that have a distance, for the average pace or speed.
    /// `nil` if none has one.
    var measured: (duration: TimeInterval, distanceInMeters: Double)? {
        let measured = workouts.filter { ($0.distanceInMeters ?? 0) > 0 }
        guard !measured.isEmpty else { return nil }
        return (measured.map(\.duration).reduce(0, +), measured.compactMap(\.distanceInMeters).reduce(0, +))
    }
}
