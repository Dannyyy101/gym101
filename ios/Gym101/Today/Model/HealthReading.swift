import Foundation
import HealthKit

/// One value of a quantity type at a point in time, in the type's unit.
struct HealthReading {
    let date: Date
    let value: Double

    /// The quantity samples as readings in `unit`, at their start. Other samples are left out.
    static func readings(from samples: [HKSample], in unit: HKUnit?) -> [HealthReading] {
        guard let unit else { return [] }
        return samples.compactMap { sample in
            guard let quantitySample = sample as? HKQuantitySample, quantitySample.quantity.is(compatibleWith: unit) else {
                return nil
            }
            return HealthReading(date: quantitySample.startDate, value: quantitySample.quantity.doubleValue(for: unit))
        }
    }

    /// The mean of the values, `nil` if there are none.
    static func mean(of readings: [HealthReading]) -> Double? {
        guard !readings.isEmpty else { return nil }
        return readings.map(\.value).reduce(0, +) / Double(readings.count)
    }
}
