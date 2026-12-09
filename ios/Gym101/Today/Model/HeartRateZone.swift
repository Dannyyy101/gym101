/// Heart rate zone as a share of the maximum heart rate (decision 0039). Each minute in a zone
/// adds the zone's number to the day's load: a minute in zone 5 counts five times as much as one
/// in zone 1. Below 50 % no load is added.
enum HeartRateZone: Int, CaseIterable, Comparable {
    case one = 1, two, three, four, five

    /// Lowest share of the maximum heart rate in the zone: 50 %, 60 %, … 90 %.
    var lowerBound: Double {
        0.4 + 0.1 * Double(rawValue)
    }

    /// Load of one minute in the zone.
    var weight: Double {
        Double(rawValue)
    }

    /// The zone of a heart rate, `nil` below zone 1.
    static func zone(of heartRate: Double, maxHeartRate: Double) -> HeartRateZone? {
        let share = heartRate / maxHeartRate
        return allCases.last { share >= $0.lowerBound }
    }

    static func < (lhs: HeartRateZone, rhs: HeartRateZone) -> Bool {
        lhs.rawValue < rhs.rawValue
    }
}
