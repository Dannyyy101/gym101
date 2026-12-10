/// A set's values in one line, e.g. "80 kg · 8 reps".
enum SetSummary {
    static func text(of set: TemplateSetValue, fields: [SetField]) -> String {
        fields.map { $0.text(of: set) }.joined(separator: " · ")
    }

    /// "1", or "1 L" / "1 R" for a set of one side (decision 0035).
    static func number(_ number: Int, side: String?) -> String {
        switch side {
        case "left": "\(number) L"
        case "right": "\(number) R"
        case .some: "\(number) ?"
        case nil: "\(number)"
        }
    }
}
