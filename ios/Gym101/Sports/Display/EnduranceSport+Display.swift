extension EnduranceSport {
    /// SF Symbol of the sport, as Apple's Workout app shows it.
    var systemImage: String {
        switch self {
        case .run: "figure.run"
        case .bike: "figure.outdoor.cycle"
        case .swim: "figure.pool.swim"
        }
    }

    /// The workouts of the sport, e.g. "Runs".
    var pluralName: String {
        switch self {
        case .run: "Runs"
        case .bike: "Rides"
        case .swim: "Swims"
        }
    }

    /// One workout of the sport in running text, e.g. "run".
    var singularName: String {
        switch self {
        case .run: "run"
        case .bike: "ride"
        case .swim: "swim"
        }
    }

    /// Label of the average: runs and swims show the pace, rides the speed.
    var averageTitle: String {
        self == .bike ? "Avg Speed" : "Avg Pace"
    }
}
