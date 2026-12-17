import SwiftUI

/// The biological age on its dial, or what is missing to compute it.
struct BiologicalAgeCard: View {
    /// `nil` until loaded.
    let result: BiologicalAgeResult?

    var body: some View {
        VStack(spacing: 12) {
            BiologicalAgeDial(age: age)
                .frame(maxWidth: .infinity)
            if case .missing(let requirements) = result {
                MissingRequirementsList(requirements: requirements)
            }
        }
        .card()
    }

    private var age: BiologicalAge? {
        guard case .available(let age) = result else { return nil }
        return age
    }
}
