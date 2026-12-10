import Foundation
import OSLog
import SwiftData
import WatchConnectivity

/// Keeps the catalog on Apple Watch up to date (decision 0061): builds it again after every save of
/// the local data, e.g. a changed template, a finished workout, or a sync, and sends it if it changed.
@MainActor
final class WatchCatalogPublisher {
    /// Saves often come in bursts (a sync, typing); the catalog is built once they pause.
    private static let delay = Duration.seconds(1)
    private let link: TrainingLink
    private let context: ModelContext
    private let logger = Logger(subsystem: "com.gym101.Gym101", category: "TrainingLink")
    private var lastSent: TrainingCatalog?
    private var scheduled: Task<Void, Never>?
    private var observer: NSObjectProtocol?

    init(link: TrainingLink, modelContainer: ModelContainer) {
        self.link = link
        context = modelContainer.mainContext
    }

    /// Sends the catalog now and after every later save.
    func start() {
        observer = NotificationCenter.default.addObserver(forName: ModelContext.didSave, object: nil, queue: .main) { [weak self] _ in
            Task { @MainActor in self?.schedule() }
        }
        schedule()
    }

    private func schedule() {
        scheduled?.cancel()
        scheduled = Task {
            try? await Task.sleep(for: Self.delay)
            guard !Task.isCancelled else { return }
            publish()
        }
    }

    private func publish() {
        guard WCSession.isSupported(), WCSession.default.isWatchAppInstalled else { return }
        do {
            let catalog = try TrainingCatalogBuilder.build(in: context)
            guard catalog != lastSent else { return }
            link.send(catalog)
            lastSent = catalog
        } catch {
            logger.error("Building the catalog for Apple Watch failed: \(error.localizedDescription)")
        }
    }
}
