import Foundation

/// The stress at one point in time (decision 0044).
struct StressReading: Identifiable {
    let date: Date
    /// 0 to 100.
    let score: Int

    var id: Date {
        date
    }

    var level: StressLevel {
        StressLevel(score: score)
    }
}
