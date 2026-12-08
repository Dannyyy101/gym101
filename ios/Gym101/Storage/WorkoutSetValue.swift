/// The values of one completed set of a finished workout. Which values are used depends on the
/// exercise's tracking type (e.g. reps and weight for weight × reps); the others stay `nil`.
struct WorkoutSetValue: Codable, Hashable {
    var reps: Int?
    var weightKg: Double?
    var durationSeconds: Int?
    var distanceMeters: Double?
}
