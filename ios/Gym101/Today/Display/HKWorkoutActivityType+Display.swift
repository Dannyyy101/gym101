import HealthKit

extension HKWorkoutActivityType {
    /// Name of the activity as Apple's Fitness app writes it. Activities not listed are "Workout".
    var name: String {
        switch self {
        case .traditionalStrengthTraining: "Traditional Strength Training"
        case .functionalStrengthTraining: "Functional Strength Training"
        case .highIntensityIntervalTraining: "HIIT"
        case .coreTraining: "Core Training"
        case .crossTraining: "Cross Training"
        case .running: "Running"
        case .walking: "Walking"
        case .hiking: "Hiking"
        case .cycling: "Cycling"
        case .swimming: "Swimming"
        case .rowing: "Rowing"
        case .elliptical: "Elliptical"
        case .stairClimbing: "Stair Stepper"
        case .yoga: "Yoga"
        case .pilates: "Pilates"
        case .flexibility: "Flexibility"
        case .cooldown: "Cooldown"
        case .mixedCardio: "Mixed Cardio"
        case .dance: "Dance"
        case .soccer: "Soccer"
        case .tennis: "Tennis"
        case .boxing: "Boxing"
        case .martialArts: "Martial Arts"
        case .climbing: "Climbing"
        default: "Workout"
        }
    }
}
