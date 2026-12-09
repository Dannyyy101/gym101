import Observation

/// The friends and incoming requests shown on the friends page.
@MainActor
@Observable
final class FriendsModel {
    enum Phase {
        case loading
        case failed
        case loaded
    }

    private(set) var phase = Phase.loading
    private(set) var requests: [IncomingRequest] = []
    private(set) var friends: [Components.Schemas.UserSummary] = []
    /// Set when accepting, declining or removing failed.
    var hasActionFailed = false

    /// Loads both lists. A failed reload keeps the lists already shown.
    func load(with service: FriendsService) async {
        do {
            let requests = try await service.incomingRequests()
            let friends = try await service.friends()
            self.requests = requests
            self.friends = friends
            phase = .loaded
        } catch {
            if phase != .loaded {
                phase = .failed
            }
        }
    }

    func accept(_ request: IncomingRequest, with service: FriendsService) async {
        await perform(with: service) { try await service.accept(requestID: request.id) }
    }

    func decline(_ request: IncomingRequest, with service: FriendsService) async {
        await perform(with: service) { try await service.decline(requestID: request.id) }
    }

    /// Removes the friends from the list right away, then on the server.
    func remove(_ removed: [Components.Schemas.UserSummary], with service: FriendsService) async {
        friends.removeAll { friend in removed.contains { $0.id == friend.id } }
        await perform(with: service) {
            for friend in removed {
                try await service.removeFriend(userID: friend.id)
            }
        }
    }

    /// Runs a change and reloads, so the lists show what the server has.
    private func perform(with service: FriendsService, _ change: () async throws -> Void) async {
        do {
            try await change()
        } catch {
            hasActionFailed = true
        }
        await load(with: service)
    }
}
