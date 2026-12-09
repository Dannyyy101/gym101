import Foundation

/// Formats the amounts of the nutrition pages.
enum AmountFormat {
    /// A whole number with grouping, e.g. "1,410".
    static func whole(_ value: Double) -> String {
        value.formatted(.number.precision(.fractionLength(0)))
    }

    /// Grams as "142 g", or "–" if unknown. Small amounts get one decimal, e.g. "3.1 g".
    static func grams(_ value: Double?) -> String {
        guard let value else { return "–" }
        let digits = value < 10 ? 1 : 0
        return "\(value.formatted(.number.precision(.fractionLength(digits)))) g"
    }
}
