/// The target values of one set of a workout template. Which values are used depends on the
/// exercise's tracking type (e.g. reps and weight for weight × reps); the others stay `nil`.
struct TemplateSetValue: Codable, Hashable {
    /// The side the set is done with (`SetSide` API value), for exercises tracked per side: one
    /// set row per side. `nil` for a set that counts for both sides at once.
    var side: String?
    var reps: Int?
    var weightKg: Double?
    var durationSeconds: Int?
    var distanceMeters: Double?
    /// Rest after this set, `nil` for no rest timer.
    var restSeconds: Int?
}
