/// A value column of the set table, after the set number.
enum SetColumn: Hashable {
    case weight
    case reps
    case duration
    case distance
    case rest

    var title: String {
        switch self {
        case .weight: "kg"
        case .reps: "Reps"
        case .duration: "Time"
        case .distance: "Meters"
        case .rest: "Rest"
        }
    }

    /// The value columns of an exercise's tracking type. Unknown types get weight and reps.
    static func values(for trackingTypeValue: String) -> [SetColumn] {
        switch TrackingType(rawValue: trackingTypeValue) ?? .weightReps {
        case .weightReps: [.weight, .reps]
        case .reps: [.reps]
        case .time: [.duration]
        case .distance: [.distance]
        }
    }

    /// The column's value of a set as shown in the table, `nil` if it isn't set.
    func displayValue(of set: TemplateSetValue) -> String? {
        switch self {
        case .weight: set.weightKg.map(SetValueFormat.number)
        case .reps: set.reps.map(String.init)
        case .duration: set.durationSeconds.map(String.init)
        case .distance: set.distanceMeters.map(SetValueFormat.number)
        case .rest: set.restSeconds.map(SetValueFormat.duration)
        }
    }

    /// Unit shown after the value inside the cell, e.g. "12 reps". The others are in the title.
    var unit: String? {
        switch self {
        case .reps: "reps"
        case .duration: "sec"
        case .weight, .distance, .rest: nil
        }
    }
}
