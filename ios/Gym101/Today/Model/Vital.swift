/// A value of the health monitor (decision 0059), in the order it is shown.
enum Vital: CaseIterable {
    case respiratoryRate
    case restingHeartRate
    case heartRateVariability
    case oxygenSaturation
    case wristTemperature
    case sleep
}
