/// A value of a set as the watch shows and changes it. Which ones an exercise has depends on its
/// tracking type, like the columns of the set table on the iPhone.
enum SetField: Hashable {
    case weight
    case reps
    case duration
    case distance

    /// The fields of a `TrackingType` API value. Unknown types get weight and reps.
    static func fields(for trackingType: String?) -> [SetField] {
        switch trackingType {
        case "reps": [.reps]
        case "time": [.duration]
        case "distance": [.distance]
        default: [.weight, .reps]
        }
    }

    var title: String {
        switch self {
        case .weight: "Weight"
        case .reps: "Reps"
        case .duration: "Time"
        case .distance: "Distance"
        }
    }

    /// How much one step of the editor changes the value.
    var step: Double {
        switch self {
        case .weight: 2.5
        case .reps: 1
        case .duration: 5
        case .distance: 10
        }
    }

    /// The value with its unit, e.g. "80 kg", "–" if it isn't set.
    func text(of set: TemplateSetValue) -> String {
        guard let value = value(of: set) else { return "–" }
        switch self {
        case .weight: return "\(SetValueFormat.number(value)) kg"
        case .reps: return "\(Int(value)) reps"
        case .duration: return SetValueFormat.duration(Int(value))
        case .distance: return "\(SetValueFormat.number(value)) m"
        }
    }

    func value(of set: TemplateSetValue) -> Double? {
        switch self {
        case .weight: set.weightKg
        case .reps: set.reps.map(Double.init)
        case .duration: set.durationSeconds.map(Double.init)
        case .distance: set.distanceMeters
        }
    }

    /// The set with this field's value replaced; whole-number fields are rounded.
    func setting(_ value: Double, in set: TemplateSetValue) -> TemplateSetValue {
        var set = set
        switch self {
        case .weight: set.weightKg = value
        case .reps: set.reps = Int(value.rounded())
        case .duration: set.durationSeconds = Int(value.rounded())
        case .distance: set.distanceMeters = value
        }
        return set
    }
}
