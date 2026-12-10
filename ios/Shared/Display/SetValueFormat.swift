/// Formats the target values of a template set.
enum SetValueFormat {
    /// "01:30" for 90 seconds.
    static func duration(_ seconds: Int) -> String {
        Duration.seconds(seconds).formatted(.time(pattern: .minuteSecond(padMinuteToLength: 2)))
    }

    /// "72,5" or "72.5", depending on the language; never with thousands separators.
    static func number(_ value: Double) -> String {
        value.formatted(.number.grouping(.never))
    }
}
