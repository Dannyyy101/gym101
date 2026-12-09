import Foundation

/// How stressed the body was on one day (decision 0044).
struct Stress {
    /// The day's readings, oldest first. Never empty.
    let readings: [StressReading]
    /// The latest heart rate variability reading, `nil` if there is none.
    let latestVariability: HealthReading?
    /// Mean of the readings while asleep, `nil` without any.
    let averageAsleep: Int?
    /// Mean of the readings outside workouts, `nil` without any.
    let averageOutsideWorkouts: Int?

    private var latest: StressReading {
        readings[readings.count - 1]
    }

    /// The latest reading, 0 to 100.
    var current: Int {
        latest.score
    }

    var highest: Int {
        readings.map(\.score).max() ?? 0
    }

    var lowest: Int {
        readings.map(\.score).min() ?? 0
    }

    var average: Int {
        StressCalculator.average(of: readings) ?? 0
    }

    /// When the latest reading was taken.
    var updatedAt: Date {
        latest.date
    }

    var level: StressLevel {
        StressLevel(score: current)
    }

    /// Share of the highest score, 0 to 1.
    var progress: Double {
        Double(current) / 100
    }
}
