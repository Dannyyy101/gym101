/// A body part (API value, e.g. "biceps") and how strongly an exercise works it, from 1 to 5.
struct BodyPartLoadValue: Codable, Hashable {
    var bodyPart: String
    var intensity: Int
}
