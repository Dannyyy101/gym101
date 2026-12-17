import Foundation

/// How long the user trains strength (decision 0086).
enum StrengthTrainingTime {
    /// Minutes per week over the last 60 days, from the workouts' times.
    static func weeklyMinutes(of workouts: [DateInterval], before now: Date) -> Double {
        let window = BiologicalAgeWindow.days(before: now).interval
        let total = workouts.filter { window.contains($0.start) }.reduce(0) { $0 + $1.duration }
        let weeks = Double(BiologicalAgeWindow.dayCount) / 7
        return total / 60 / weeks
    }
}
