/// One vital of one day with the range that is normal for it.
struct VitalReading: Identifiable {
    let vital: Vital
    /// `nil` if Apple Health has no value for the day.
    let value: Double?
    /// `nil` without enough earlier days.
    let normalRange: ClosedRange<Double>?

    var id: Vital {
        vital
    }

    /// `nil` without value or range.
    var status: VitalStatus? {
        guard let value, let normalRange else { return nil }
        return VitalStatus(value: value, normalRange: normalRange)
    }
}
