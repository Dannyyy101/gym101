/// How many years a value makes the user younger or older (decision 0086). The years grow linearly
/// from the neutral value to a limit on each side and stay the same beyond it.
struct AgeGapScale {
    /// The value from which on the years no longer change.
    struct Limit {
        let value: Double
        /// Negative if younger, positive if older.
        let years: Double
    }

    /// The value that counts 0 years.
    let neutral: Double
    let younger: Limit
    /// `nil` if the value can't make the user older.
    let older: Limit?

    /// The gap in years, negative if younger.
    func gap(for value: Double) -> Double {
        guard let limit = limit(onSideOf: value) else { return 0 }
        let share = (value - neutral) / (limit.value - neutral)
        return limit.years * min(share, 1)
    }

    /// The limit on the side of the neutral value on which `value` lies, `nil` if there is none.
    private func limit(onSideOf value: Double) -> Limit? {
        [younger, older].compactMap { $0 }.first { (value - neutral) * ($0.value - neutral) > 0 }
    }
}
