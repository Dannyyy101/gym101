/// What the amount of a food is counted in.
enum AmountUnit: String, CaseIterable, Identifiable {
    case grams = "Grams"
    case serving = "Serving"

    var id: String { rawValue }
}
