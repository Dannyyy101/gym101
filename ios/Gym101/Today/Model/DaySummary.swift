import Foundation

/// Strain, recovery, sleep, stress, and energy of one day.
struct DaySummary: Identifiable {
    /// Start of the day.
    let day: Date
    let strain: Strain
    /// `nil` if there isn't enough data yet.
    let recovery: Recovery?
    /// The night that ended on this day, `nil` without sleep data.
    let night: Night?
    /// `nil` without heart rate variability readings on the day or enough earlier ones.
    let stress: Stress?
    /// The latest heart rate on the day, `nil` without heart rates.
    let latestHeartRate: HealthReading?
    /// Energy left in %, `nil` without recovery and sleep score.
    let energy: Int?
    /// Active energy burned on the day in kilocalories, as Apple Health shows it.
    let activeEnergy: Double?
    /// Workouts that started on the day.
    let workouts: [WorkoutSummary]
    /// The values of the health monitor, one per vital.
    let vitals: [VitalReading]

    var id: Date {
        day
    }
}
