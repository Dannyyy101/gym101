import HealthKit

/// An Apple Health data type the app reads (decision 0038).
struct HealthDataType {
    let sampleType: HKSampleType
    /// Unit the app reads the values of a quantity type in, `nil` for other types.
    let unit: HKUnit?

    static func quantity(_ identifier: HKQuantityTypeIdentifier, _ unit: HKUnit) -> HealthDataType {
        HealthDataType(sampleType: HKQuantityType(identifier), unit: unit)
    }

    static func category(_ identifier: HKCategoryTypeIdentifier) -> HealthDataType {
        HealthDataType(sampleType: HKCategoryType(identifier), unit: nil)
    }

    static let workout = HealthDataType(sampleType: HKWorkoutType.workoutType(), unit: nil)
}
