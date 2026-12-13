/// A sport of the Training page (decision 0081). Strength trainings run in gym101; the endurance
/// sports are recorded in Apple's Workout app and read from Apple Health.
enum TrainingSport: CaseIterable, Identifiable {
    case strength
    case run
    case bike
    case swim

    var id: Self {
        self
    }

    var title: String {
        switch self {
        case .strength: "Strength"
        case .run: "Run"
        case .bike: "Bike"
        case .swim: "Swim"
        }
    }

    /// The endurance sport, `nil` for strength.
    var enduranceSport: EnduranceSport? {
        switch self {
        case .strength: nil
        case .run: .run
        case .bike: .bike
        case .swim: .swim
        }
    }
}
