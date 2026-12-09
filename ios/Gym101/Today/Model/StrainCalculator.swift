import Foundation

/// Computes the strain of a day from its heart rate readings (decision 0039).
enum StrainCalculator {
    /// Load at which the score reaches about 63 % of the highest score (13.3).
    static let loadScale = 250.0
    /// Longest time one reading stands for. Longer gaps (watch not worn) add nothing.
    static let maxGap: TimeInterval = 10 * 60

    /// The strain of the readings of one day, with `maxHeartRate` as the top of the zones.
    static func strain(of readings: [HealthReading], maxHeartRate: Double) -> Strain {
        let minutes = zoneMinutes(of: readings, maxHeartRate: maxHeartRate)
        return Strain(score: score(forLoad: load(of: minutes)), zoneMinutes: minutes, hasHeartRates: !readings.isEmpty)
    }

    /// Each reading counts until the next one, at most `maxGap`; the last one counts nothing.
    static func zoneMinutes(of readings: [HealthReading], maxHeartRate: Double) -> [HeartRateZone: Double] {
        let sorted = readings.sorted { $0.date < $1.date }
        var minutes: [HeartRateZone: Double] = [:]
        for (reading, next) in zip(sorted, sorted.dropFirst()) {
            guard let zone = HeartRateZone.zone(of: reading.value, maxHeartRate: maxHeartRate) else { continue }
            let duration = min(next.date.timeIntervalSince(reading.date), maxGap)
            minutes[zone, default: 0] += duration / 60
        }
        return minutes
    }

    /// Minutes in each zone times the zone's weight.
    static func load(of zoneMinutes: [HeartRateZone: Double]) -> Double {
        zoneMinutes.reduce(0) { $0 + $1.key.weight * $1.value }
    }

    /// 21 × (1 − e^(−load / 250)): rises fast at first and ever slower towards 21.
    static func score(forLoad load: Double) -> Double {
        Strain.maxScore * (1 - exp(-load / loadScale))
    }
}
