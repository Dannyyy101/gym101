/// Computes the biological age: the actual age plus the gap in years of each value (decision 0086).
enum BiologicalAgeCalculator {
    /// Age from which on the reference norms apply.
    static let minimumAge = 18.0

    /// The result for the values from Apple Health and the minutes of strength training per week.
    static func result(for values: BiologicalAgeValues, strengthMinutes: Double) -> BiologicalAgeResult {
        guard let age = values.age, age >= minimumAge, let vo2Max = values.vo2Max,
              let restingHeartRate = values.restingHeartRate, let steps = values.steps,
              let exerciseMinutes = values.exerciseMinutes else {
            return .missing(missingRequirements(in: values))
        }
        let requiredGaps = [
            AgeGapScale.vo2Max.gap(for: vo2Max - ReferenceNorm.vo2Max.median(age: age, sex: values.sex)),
            AgeGapScale.restingHeartRate.gap(
                for: restingHeartRate - ReferenceNorm.restingHeartRate.median(age: age, sex: values.sex)
            ),
            AgeGapScale.steps.gap(for: steps),
            AgeGapScale.exerciseMinutes.gap(for: exerciseMinutes),
        ]
        let optionalGaps = [
            heartRateVariabilityGap(values.heartRateVariability, age: age, sex: values.sex),
            sleepGap(values.sleep),
            AgeGapScale.strengthMinutes.gap(for: strengthMinutes),
        ]
        return .available(BiologicalAge(actualYears: age, gap: (requiredGaps + optionalGaps).reduce(0, +)))
    }

    private static func missingRequirements(in values: BiologicalAgeValues) -> [BiologicalAgeRequirement] {
        BiologicalAgeRequirement.allCases.filter { requirement in
            switch requirement {
            case .dateOfBirth: values.age == nil
            case .adultAge: values.age.map { $0 < minimumAge } ?? false
            case .vo2Max: values.vo2Max == nil
            case .restingHeartRate: values.restingHeartRate == nil
            case .steps: values.steps == nil
            case .exerciseMinutes: values.exerciseMinutes == nil
            }
        }
    }

    /// 0 without a value.
    private static func heartRateVariabilityGap(_ value: Double?, age: Double, sex: ReferenceSex?) -> Double {
        guard let value else { return 0 }
        return AgeGapScale.heartRateVariability.gap(
            for: value - ReferenceNorm.heartRateVariability.median(age: age, sex: sex)
        )
    }

    /// Regularity counts about twice as much as duration. 0 without sleep data.
    private static func sleepGap(_ sleep: SleepPattern?) -> Double {
        guard let sleep else { return 0 }
        return AgeGapScale.sleepRegularity.gap(for: sleep.regularity) + AgeGapScale.sleepHours.gap(for: sleep.hours)
    }
}
