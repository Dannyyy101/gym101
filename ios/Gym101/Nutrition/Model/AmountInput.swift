import Foundation

/// Reads the amount a user typed.
enum AmountInput {
    /// The number in `text`, `nil` unless it is above 0. Accepts a comma as the decimal separator.
    static func number(from text: String) -> Double? {
        let value = Double(text.trimmingCharacters(in: .whitespaces).replacingOccurrences(of: ",", with: "."))
        guard let value, value.isFinite, value > 0 else { return nil }
        return value
    }

    /// The grams the typed number stands for: itself for grams, or that many servings of
    /// `servingGrams`. `nil` if the input is not a number above 0.
    static func grams(from text: String, unit: AmountUnit, servingGrams: Double?) -> Double? {
        guard let number = number(from: text) else { return nil }
        switch unit {
        case .grams: return number
        case .serving: return servingGrams.map { number * $0 }
        }
    }
}
