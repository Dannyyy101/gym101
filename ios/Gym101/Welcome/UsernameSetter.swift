import Foundation

/// Sends the chosen username to the API.
struct UsernameSetter {
    enum Outcome {
        case saved
        case taken
        /// The user already has a username, e.g. from another device.
        case alreadySet
        case invalid
    }

    let client: Client

    func set(_ username: String) async throws -> Outcome {
        switch try await client.setUsername(body: .json(.init(username: username))) {
        case .ok: return .saved
        case .conflict: return .taken
        case .forbidden: return .alreadySet
        case .unprocessableContent: return .invalid
        default: throw UsernameSetterError.unexpectedResponse
        }
    }
}

enum UsernameSetterError: Error {
    case unexpectedResponse
}
