import Observation
import OSLog

/// The summaries the Today page and its pages show. The Today page owns it and loads it.
@MainActor
@Observable
final class HealthSummaryModel {
    /// The last 7 days, oldest first, today last. Empty until loaded.
    private(set) var summaries: [DaySummary] = []
    private(set) var hasLoaded = false
    @ObservationIgnored private let logger = Logger(subsystem: "com.gym101.Gym101", category: "Health")

    /// The day the Today page shows: until the user woke up, the day before (decision 0058).
    var today: DaySummary? {
        ShownDay.today(in: summaries, at: .now)
    }

    /// Reads Apple Health anew. A failed read keeps what was shown before.
    func load(from store: HealthStore) async {
        do {
            summaries = try await HealthSummaryLoader(store: store).summaries()
        } catch {
            logger.error("Reading Apple Health failed: \(error.localizedDescription)")
        }
        hasLoaded = true
    }
}
