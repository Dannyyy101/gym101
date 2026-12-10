import Foundation

/// The invitation endpoints of the API (decision 0063). Invitations are not synced, so every call
/// needs a connection.
struct TrainingInvitationService {
    let client: Client

    /// All invitations the user received, answered or not.
    func received() async throws -> [Components.Schemas.PageReceivedInvitation.ItemsPayloadPayload] {
        var invitations: [Components.Schemas.PageReceivedInvitation.ItemsPayloadPayload] = []
        var cursor: String?
        repeat {
            let page = try await client.listReceivedInvitations(query: .init(cursor: cursor)).ok.body.json
            invitations += page.items
            cursor = page.nextCursor
        } while cursor != nil
        return invitations
    }

    func respond(to plannedTrainingID: UUID, accepting: Bool) async throws {
        _ = try await client.respondToInvitation(
            path: .init(plannedTrainingId: plannedTrainingID.apiValue),
            body: .json(.init(status: accepting ? .accepted : .declined))
        ).ok
    }

    /// The friends invited to one of the user's planned trainings.
    func invitees(of plannedTrainingID: UUID) async throws -> [Invitee] {
        var invitees: [Invitee] = []
        var cursor: String?
        repeat {
            let page = try await client.listInvitees(
                path: .init(id: plannedTrainingID.apiValue), query: .init(cursor: cursor)
            ).ok.body.json
            invitees += page.items.map {
                Invitee(userID: $0.user.id, username: $0.user.username, pictureURL: $0.user.pictureUrl,
                        status: $0.status.value1?.rawValue ?? $0.status.value2 ?? "")
            }
            cursor = page.nextCursor
        } while cursor != nil
        return invitees
    }

    func invite(userID: String, to plannedTrainingID: UUID) async throws {
        _ = try await client.inviteFriend(path: .init(id: plannedTrainingID.apiValue, userId: userID)).ok
    }

    /// An invitation that no longer exists is not an error.
    func withdraw(userID: String, from plannedTrainingID: UUID) async throws {
        let path = Operations.WithdrawInvitation.Input.Path(id: plannedTrainingID.apiValue, userId: userID)
        switch try await client.withdrawInvitation(path: path) {
        case .noContent, .notFound: return
        default: throw TrainingInvitationError.unexpectedResponse
        }
    }
}

enum TrainingInvitationError: Error {
    case unexpectedResponse
}
