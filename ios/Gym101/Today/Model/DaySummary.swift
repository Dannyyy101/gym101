import Foundation

/// Strain, recovery, and sleep of one day.
struct DaySummary: Identifiable {
    /// Start of the day.
    let day: Date
    let strain: Strain
    /// `nil` if there isn't enough data yet.
    let recovery: Recovery?
    /// The night that ended on this day, `nil` without sleep data.
    let night: Night?
    /// Active energy burned on the day in kilocalories, as Apple Health shows it.
    let activeEnergy: Double?
    /// Workouts that started on the day.
    let workouts: [WorkoutSummary]

    var id: Date {
        day
    }
}
