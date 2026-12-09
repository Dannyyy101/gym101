/// The friend endpoints of the API (decision 0042). Friendships are not synced, so every call
/// needs a connection.
struct FriendsService {
    /// Shortest search query the API accepts.
    static let minimumQueryLength = 2

    enum SendOutcome {
        case sent
        /// The two users already have a request or friendship.
        case alreadyConnected
        case usernameMissing
        case userNotFound
    }

    let client: Client

    /// All friends, ordered by username.
    func friends() async throws -> [Components.Schemas.UserSummary] {
        var friends: [Components.Schemas.UserSummary] = []
        var cursor: String?
        repeat {
            let page = try await client.listFriends(query: .init(cursor: cursor)).ok.body.json
            friends += page.items.map(\.user)
            cursor = page.nextCursor
        } while cursor != nil
        return friends
    }

    /// All pending requests sent to the signed-in user, newest first.
    func incomingRequests() async throws -> [IncomingRequest] {
        var requests: [IncomingRequest] = []
        var cursor: String?
        repeat {
            let page = try await client.listIncomingRequests(query: .init(cursor: cursor)).ok.body.json
            requests += page.items.map { IncomingRequest(id: $0.id, sender: $0.user) }
            cursor = page.nextCursor
        } while cursor != nil
        return requests
    }

    /// The first page of users whose username starts with `query`.
    func users(matching query: String) async throws -> [Components.Schemas.UserSummary] {
        let page = try await client.searchUsers(query: .init(query: query)).ok.body.json
        return page.items.map { .init(id: $0.id, username: $0.username) }
    }

    func sendRequest(to userID: String) async throws -> SendOutcome {
        switch try await client.sendFriendRequest(body: .json(.init(userId: userID))) {
        case .created: return .sent
        case .conflict: return .alreadyConnected
        case .forbidden: return .usernameMissing
        case .notFound: return .userNotFound
        default: throw FriendsServiceError.unexpectedResponse
        }
    }

    /// A request that no longer exists is not an error: the sender cancelled it.
    func accept(requestID: String) async throws {
        switch try await client.acceptFriendRequest(path: .init(id: requestID)) {
        case .ok, .notFound: return
        default: throw FriendsServiceError.unexpectedResponse
        }
    }

    /// A request that no longer exists is not an error: the sender cancelled it.
    func decline(requestID: String) async throws {
        switch try await client.deleteFriendRequest(path: .init(id: requestID)) {
        case .noContent, .notFound: return
        default: throw FriendsServiceError.unexpectedResponse
        }
    }

    /// A friendship that no longer exists is not an error: the other user ended it.
    func removeFriend(userID: String) async throws {
        switch try await client.deleteFriend(path: .init(userId: userID)) {
        case .noContent, .notFound: return
        default: throw FriendsServiceError.unexpectedResponse
        }
    }
}

enum FriendsServiceError: Error {
    case unexpectedResponse
}
