import HealthKit

extension HealthDataType {
    static let heartRate = quantity(.heartRate, beatsPerMinute)
    static let restingHeartRate = quantity(.restingHeartRate, beatsPerMinute)
    static let heartRateVariability = quantity(.heartRateVariabilitySDNN, .secondUnit(with: .milli))
    static let activeEnergy = quantity(.activeEnergyBurned, .kilocalorie())
    static let sleep = category(.sleepAnalysis)
    static let respiratoryRate = quantity(.respiratoryRate, HKUnit.count().unitDivided(by: .minute()))
    static let oxygenSaturation = quantity(.oxygenSaturation, .percent())
    static let wristTemperature = quantity(.appleSleepingWristTemperature, .degreeCelsius())
    static let bodyMass = quantity(.bodyMass, .gramUnit(with: .kilo))

    /// Every type the app reads. A new type is one more entry: the app asks for access to it on
    /// the next launch.
    static let all: [HealthDataType] = [
        // Activity
        .quantity(.stepCount, .count()),
        activeEnergy,
        .quantity(.basalEnergyBurned, .kilocalorie()),
        .quantity(.distanceWalkingRunning, .meter()),
        .quantity(.distanceCycling, .meter()),
        .quantity(.distanceSwimming, .meter()),
        .quantity(.appleExerciseTime, .minute()),
        .quantity(.flightsClimbed, .count()),
        // Body
        bodyMass,
        .quantity(.bodyFatPercentage, .percent()),
        .quantity(.leanBodyMass, .gramUnit(with: .kilo)),
        .quantity(.height, .meter()),
        // Heart
        heartRate,
        restingHeartRate,
        heartRateVariability,
        .quantity(.walkingHeartRateAverage, beatsPerMinute),
        .quantity(.vo2Max, HKUnit(from: "ml/kg*min")),
        // Sleep
        sleep,
        // Vitals
        respiratoryRate,
        oxygenSaturation,
        wristTemperature,
        // Workouts
        .workout,
        // Nutrition
        .quantity(.dietaryEnergyConsumed, .kilocalorie()),
        .quantity(.dietaryProtein, .gram()),
        .quantity(.dietaryCarbohydrates, .gram()),
        .quantity(.dietaryFatTotal, .gram()),
        .quantity(.dietaryWater, .literUnit(with: .milli)),
    ]

    private static var beatsPerMinute: HKUnit {
        HKUnit.count().unitDivided(by: .minute())
    }
}
