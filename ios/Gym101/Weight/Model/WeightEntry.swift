import Foundation
import HealthKit

/// One body weight in Apple Health, logged in this app, another app, or by a scale (decision 0080).
struct WeightEntry: Identifiable, Equatable {
    let id: UUID
    let date: Date
    let kilograms: Double

    /// The body mass samples as entries, in the order of the samples. Other samples are left out.
    static func entries(from samples: [HKSample]) -> [WeightEntry] {
        guard let unit = HealthDataType.bodyMass.unit else { return [] }
        return samples.compactMap { sample in
            guard let quantitySample = sample as? HKQuantitySample, quantitySample.quantity.is(compatibleWith: unit) else {
                return nil
            }
            return WeightEntry(
                id: quantitySample.uuid,
                date: quantitySample.startDate,
                kilograms: quantitySample.quantity.doubleValue(for: unit)
            )
        }
    }
}
