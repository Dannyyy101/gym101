/// How rest times after a set are offered and shown.
enum RestTime {
    /// The rest times offered in the picker, in seconds. `nil` is no rest timer.
    static let options: [Int?] = [nil, 30, 45, 60, 90, 120, 150, 180, 240, 300]

    /// The options, plus `current` if it isn't one of them (e.g. set on another device).
    static func options(including current: Int?) -> [Int?] {
        options.contains(current) ? options : options + [current]
    }

    /// "01:30", or "No Rest" for `nil`.
    static func displayName(of seconds: Int?) -> String {
        guard let seconds else { return "No Rest" }
        return SetValueFormat.duration(seconds)
    }
}
