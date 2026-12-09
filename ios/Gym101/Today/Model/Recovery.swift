/// How ready the body is for strain on one day (decision 0039), with the values it comes from.
struct Recovery {
    /// 0 to 100 %.
    let score: Int
    /// Last night's heart rate variability (SDNN) in milliseconds.
    let heartRateVariability: Double
    /// Mean of the nights of the 30 days before, in milliseconds.
    let heartRateVariabilityBaseline: Double
    /// The day's resting heart rate in beats per minute, `nil` if Apple Health has none.
    let restingHeartRate: Double?
    /// Mean of the 30 days before, `nil` without resting heart rates.
    let restingHeartRateBaseline: Double?
    /// Share of the sleep need slept last night, `nil` without sleep data.
    let sleepPerformance: Double?

    var level: RecoveryLevel {
        RecoveryLevel(score: score)
    }

    /// Share of the highest score, 0 to 1.
    var progress: Double {
        Double(score) / 100
    }
}
