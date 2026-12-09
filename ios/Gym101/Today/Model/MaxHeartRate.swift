/// Estimated maximum heart rate (decision 0039).
enum MaxHeartRate {
    /// Used when the age isn't known.
    static let fallback = 190.0

    /// 208 − 0.7 × age (Tanaka), or `fallback` without an age.
    static func estimate(age: Int?) -> Double {
        guard let age else { return fallback }
        return 208 - 0.7 * Double(age)
    }
}
