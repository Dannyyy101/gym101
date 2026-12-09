import Foundation

/// The values of the health monitor (decision 0059).
extension HealthHistory {
    /// Every vital of the day starting at `day`, compared to the 30 days before.
    func vitals(of day: Date) -> [VitalReading] {
        let calendar = Calendar.current
        let earlierDays = (1...Self.baselineDays).compactMap { calendar.date(byAdding: .day, value: -$0, to: day) }
        let night = SleepNights.night(endingOn: day, from: sleepSegments)
        let earlierNights = earlierDays.map { (day: $0, night: SleepNights.night(endingOn: $0, from: sleepSegments)) }
        return Vital.allCases.map { vital in
            VitalReading(
                vital: vital,
                value: value(of: vital, on: day, night: night),
                normalRange: NormalRange.range(
                    of: earlierNights.compactMap { value(of: vital, on: $0.day, night: $0.night) }
                )
            )
        }
    }

    /// The value of a vital on one day: resting heart rate as Apple Health recorded it on the day,
    /// everything else from the night that ended on it.
    private func value(of vital: Vital, on day: Date, night: Night?) -> Double? {
        switch vital {
        case .respiratoryRate: nightMean(of: respiratoryRates, on: day, night: night)
        case .restingHeartRate: restingHeartRate(of: day)
        case .heartRateVariability: heartRateVariability(of: day, night: night)
        case .oxygenSaturation: nightMean(of: oxygenSaturations, on: day, night: night)
        case .wristTemperature: wristTemperature(of: day)
        case .sleep: night?.asleepDuration
        }
    }

    /// Mean of the readings while asleep, or from 20:00 to 8:00 without sleep data.
    private func nightMean(of readings: [HealthReading], on day: Date, night: Night?) -> Double? {
        let interval = night?.interval ?? nightWithoutSleepData(endingOn: day)
        return HealthReading.mean(of: readings.filter { interval.contains($0.date) })
    }

    /// Apple Watch records one wrist temperature per sleep, starting with it, which can be shortly
    /// before the first sleep segment. So the whole night window counts.
    private func wristTemperature(of day: Date) -> Double? {
        let window = SleepNights.window(endingOn: day)
        return HealthReading.mean(of: wristTemperatures.filter { window.contains($0.date) && $0.date != window.end })
    }
}
