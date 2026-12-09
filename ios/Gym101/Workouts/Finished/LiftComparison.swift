/// How many of an object a workout's volume adds up to.
struct LiftComparison {
    let object: LiftedObject
    let count: Double

    init(volumeKg: Double, object: LiftedObject) {
        self.object = object
        count = volumeKg / object.weightKg
    }

    /// Whether the count is big enough to show as a number: at least 0.1. Workouts without
    /// weights have a count of 0.
    var hasNumber: Bool {
        count >= 0.1
    }

    /// "You lifted 14 gorillas", "You lifted 2.5 gorillas", "You lifted 1 gorilla".
    var sentence: String {
        let number = Self.formatted(count)
        let name = number == "1" ? object.singular : object.plural
        return "You lifted \(number) \(name)"
    }

    /// One decimal below 10, so small workouts still get a number; whole numbers from 10 on.
    private static func formatted(_ count: Double) -> String {
        let fractionLength = count < 10 ? 0...1 : 0...0
        return count.formatted(.number.precision(.fractionLength(fractionLength)))
    }
}
