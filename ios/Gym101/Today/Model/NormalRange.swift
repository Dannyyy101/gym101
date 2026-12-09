/// The range in which a value is usual for this user (decision 0059).
enum NormalRange {
    /// Earlier days with a value needed before there is a range.
    static let minimumDays = 4
    /// Standard deviations around the mean that still count as normal.
    static let width = 2.0

    /// Mean ± 2 standard deviations of the values of the days before, `nil` with fewer than 4.
    static func range(of earlierValues: [Double]) -> ClosedRange<Double>? {
        guard earlierValues.count >= minimumDays else { return nil }
        let mean = mean(of: earlierValues)
        let spread = width * standardDeviation(of: earlierValues, mean: mean)
        return (mean - spread)...(mean + spread)
    }

    private static func mean(of values: [Double]) -> Double {
        values.reduce(0, +) / Double(values.count)
    }

    /// Sample standard deviation.
    private static func standardDeviation(of values: [Double], mean: Double) -> Double {
        let squares = values.reduce(0) { $0 + ($1 - mean) * ($1 - mean) }
        return (squares / Double(values.count - 1)).squareRoot()
    }
}
