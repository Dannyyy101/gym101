import Foundation
import OSLog
import WatchConnectivity

/// The connection between the iPhone app and the Apple Watch app (decision 0061). Each side sends
/// the latest state of its training and, from the iPhone, the catalog. A state goes three ways:
/// - as application context, which keeps only the latest and is read again at every launch,
/// - as a message, right away, while the other app is reachable,
/// - as user info, queued until delivered, when the training ended, so the end isn't lost when
///   the next training starts before the other device got it.
@MainActor
final class TrainingLink: NSObject {
    /// Called with every training state received, including the latest one from before this launch.
    var onState: ((TrainingState) -> Void)?
    /// Called with every catalog received, including the latest one from before this launch.
    var onCatalog: ((TrainingCatalog) -> Void)?

    private let session: WCSession? = WCSession.isSupported() ? WCSession.default : nil
    private let logger = Logger(subsystem: "com.gym101.Gym101", category: "TrainingLink")
    /// What this side last sent as application context; the context is always sent whole.
    private var context: [String: Any] = [:]
    /// User infos waiting for the session to be activated.
    private var pendingUserInfos: [[String: Any]] = []

    /// Starts the connection. Set the callbacks first.
    func activate() {
        guard let session else { return }
        session.delegate = self
        session.activate()
    }

    func send(_ state: TrainingState) {
        guard let data = LinkMessage.encode(state) else { return }
        let message = [LinkMessage.stateKey: data]
        updateContext(LinkMessage.stateKey, data)
        if state.status != .running {
            queue(message)
        }
        sendNow(message)
    }

    func send(_ catalog: TrainingCatalog) {
        guard let data = LinkMessage.encode(catalog) else { return }
        updateContext(LinkMessage.catalogKey, data)
    }

    private var isActivated: Bool {
        session?.activationState == .activated
    }

    private func updateContext(_ key: String, _ data: Data) {
        context[key] = data
        sendContext()
    }

    private func sendContext() {
        guard let session, isActivated, !context.isEmpty else { return }
        do {
            try session.updateApplicationContext(context)
        } catch {
            logger.debug("Updating the application context failed: \(error.localizedDescription)")
        }
    }

    private func queue(_ userInfo: [String: Any]) {
        pendingUserInfos.append(userInfo)
        sendPendingUserInfos()
    }

    private func sendPendingUserInfos() {
        guard let session, isActivated else { return }
        pendingUserInfos.forEach { session.transferUserInfo($0) }
        pendingUserInfos.removeAll()
    }

    private func sendNow(_ message: [String: Any]) {
        guard let session, isActivated, session.isReachable else { return }
        session.sendMessage(message, replyHandler: nil) { [logger] error in
            logger.debug("Sending a message failed: \(error.localizedDescription)")
        }
    }

    /// Hands what a received dictionary contains to the callbacks.
    private func receive(state: TrainingState?, catalog: TrainingCatalog?) {
        if let catalog {
            onCatalog?(catalog)
        }
        if let state {
            onState?(state)
        }
    }

    private func didActivate() {
        sendContext()
        sendPendingUserInfos()
    }
}

extension TrainingLink: WCSessionDelegate {
    nonisolated func session(
        _ session: WCSession, activationDidCompleteWith activationState: WCSessionActivationState, error: Error?
    ) {
        if let error {
            Logger(subsystem: "com.gym101.Gym101", category: "TrainingLink")
                .error("Activating Watch Connectivity failed: \(error.localizedDescription)")
        }
        let received = session.receivedApplicationContext
        let state = LinkMessage.state(in: received)
        let catalog = LinkMessage.catalog(in: received)
        Task { @MainActor in
            didActivate()
            receive(state: state, catalog: catalog)
        }
    }

    nonisolated func session(_ session: WCSession, didReceiveApplicationContext applicationContext: [String: Any]) {
        deliver(applicationContext)
    }

    nonisolated func session(_ session: WCSession, didReceiveMessage message: [String: Any]) {
        deliver(message)
    }

    nonisolated func session(_ session: WCSession, didReceiveUserInfo userInfo: [String: Any] = [:]) {
        deliver(userInfo)
    }

    #if os(iOS)
    nonisolated func sessionDidBecomeInactive(_ session: WCSession) {}

    /// Called when the user switches to another Apple Watch; the session must be activated again for it.
    nonisolated func sessionDidDeactivate(_ session: WCSession) {
        session.activate()
    }
    #endif

    /// Decodes on the delegate's queue and hands the values to the main actor.
    private nonisolated func deliver(_ dictionary: [String: Any]) {
        let state = LinkMessage.state(in: dictionary)
        let catalog = LinkMessage.catalog(in: dictionary)
        Task { @MainActor in
            receive(state: state, catalog: catalog)
        }
    }
}
