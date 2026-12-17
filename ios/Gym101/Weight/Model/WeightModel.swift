import Foundation
import Observation
import OSLog

/// The body weights in Apple Health (decision 0080). The Health page owns it and loads it.
@MainActor
@Observable
final class WeightModel {
    /// Newest first. Empty until loaded.
    private(set) var entries: [WeightEntry] = []
    private(set) var hasLoaded = false
    @ObservationIgnored private let logger = Logger(subsystem: "com.gym101.Gym101", category: "Health")

    /// The newest weight, `nil` if there is none.
    var latest: WeightEntry? {
        entries.first
    }

    /// Reads all body weights from Apple Health anew. A failed read keeps what was shown before.
    func load(from store: HealthStore) async {
        do {
            let all = DateInterval(start: .distantPast, end: .distantFuture)
            entries = WeightEntry.entries(from: try await store.samples(of: .bodyMass, in: all)).reversed()
        } catch {
            logger.error("Reading the body weight from Apple Health failed: \(error.localizedDescription)")
        }
        hasLoaded = true
    }
}
