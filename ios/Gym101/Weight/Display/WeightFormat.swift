import Foundation

/// Text for body weights.
enum WeightFormat {
    /// Kilograms with one decimal, e.g. "82.4".
    static func kilograms(_ value: Double) -> String {
        value.formatted(.number.precision(.fractionLength(1)))
    }

    /// The day of a weight, e.g. "12 Dec 2026".
    static func day(_ date: Date) -> String {
        date.formatted(date: .abbreviated, time: .omitted)
    }

    /// The day and time of a weight, e.g. "12 Dec 2026 at 08:15".
    static func dayAndTime(_ date: Date) -> String {
        date.formatted(date: .abbreviated, time: .shortened)
    }
}
