import Foundation

/// Computes the energy left on a day (decision 0044).
enum EnergyCalculator {
    /// Points of energy a day of the highest strain uses up.
    static let strainCost = 50.0

    /// The recovery of the day, or the sleep score without recovery, minus the strain so far,
    /// within 0 to 100 %. `nil` without either.
    static func energy(recovery: Recovery?, night: Night?, strain: Strain) -> Int? {
        guard let start = recovery?.score ?? night?.score else { return nil }
        let used = strain.hasHeartRates ? strain.progress * strainCost : 0
        return Int(min(max(Double(start) - used, 0), 100).rounded())
    }
}
