/// How hard the body worked on one day (decision 0039).
struct Strain {
    /// Highest possible score.
    static let maxScore = 21.0

    /// 0 to 21. Each point is harder to reach than the one before.
    let score: Double
    /// Minutes spent in each heart rate zone. Zones without minutes are missing.
    let zoneMinutes: [HeartRateZone: Double]
    /// Whether Apple Health had heart rates for the day. Without them the score means nothing.
    let hasHeartRates: Bool

    /// Share of the highest score, 0 to 1.
    var progress: Double {
        score / Self.maxScore
    }
}
