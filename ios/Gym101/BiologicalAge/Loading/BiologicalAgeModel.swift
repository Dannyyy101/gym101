import Observation
import OSLog

/// The values from Apple Health behind the biological age. The Health page owns it and loads it.
@MainActor
@Observable
final class BiologicalAgeModel {
    /// `nil` until loaded.
    private(set) var values: BiologicalAgeValues?
    @ObservationIgnored private let logger = Logger(subsystem: "com.gym101.Gym101", category: "Health")

    /// Reads Apple Health anew. A failed read keeps what was shown before.
    func load(from store: HealthStore) async {
        do {
            values = try await BiologicalAgeLoader(store: store).values()
        } catch {
            logger.error("Reading the values for the biological age failed: \(error.localizedDescription)")
        }
    }
}
