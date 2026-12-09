/// Where a value lies compared to the normal range.
enum VitalStatus {
    case low
    case normal
    case high

    init(value: Double, normalRange: ClosedRange<Double>) {
        if value < normalRange.lowerBound {
            self = .low
        } else if value > normalRange.upperBound {
            self = .high
        } else {
            self = .normal
        }
    }
}
