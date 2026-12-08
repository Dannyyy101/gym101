extension SetSide {
    /// "L" or "R", shown next to the set number.
    var shortName: String {
        switch self {
        case .left: "L"
        case .right: "R"
        }
    }

    var displayName: String {
        switch self {
        case .left: "Left"
        case .right: "Right"
        }
    }

    /// Short name of an API value, "?" for values this app version doesn't know.
    static func shortName(of value: String) -> String {
        SetSide(rawValue: value)?.shortName ?? "?"
    }

    /// Display name of an API value, "Unknown" for values this app version doesn't know.
    static func displayName(of value: String) -> String {
        SetSide(rawValue: value)?.displayName ?? "Unknown"
    }
}
