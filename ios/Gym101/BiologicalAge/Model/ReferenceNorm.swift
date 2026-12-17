/// The median of a value among healthy people, by age and sex (decision 0086).
struct ReferenceNorm {
    /// The medians are given for every 5 years from this age on.
    private static let firstAge = 20.0
    private static let ageStep = 5.0

    /// Medians at the ages 20, 25, …, 80.
    let male: [Double]
    let female: [Double]

    /// The median at an age, for everyone between two given ages on the line between them. Below 20
    /// and above 80, it is the median at 20 and 80. Without a sex, it is the mean of both.
    func median(age: Double, sex: ReferenceSex?) -> Double {
        switch sex {
        case .male: Self.value(in: male, at: age)
        case .female: Self.value(in: female, at: age)
        case nil: (Self.value(in: male, at: age) + Self.value(in: female, at: age)) / 2
        }
    }

    private static func value(in medians: [Double], at age: Double) -> Double {
        let position = min(max((age - firstAge) / ageStep, 0), Double(medians.count - 1))
        let lower = Int(position)
        let upper = min(lower + 1, medians.count - 1)
        return medians[lower] + (medians[upper] - medians[lower]) * (position - Double(lower))
    }
}
