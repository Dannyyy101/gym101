import Foundation
import SwiftData

/// A friend's planned training the user is invited to, as last loaded from the server. Invitations
/// are not synced; this copy shows them without a connection (decision 0063).
@Model
final class TrainingInvitationRecord {
    @Attribute(.unique) var plannedTrainingID: UUID
    var hostUsername: String
    var hostPictureURL: String?
    /// `InvitationStatus` API value.
    var status: String
    /// The `InvitationContent` as JSON.
    var contentData: Data

    init(plannedTrainingID: UUID, hostUsername: String, hostPictureURL: String?, status: String, contentData: Data) {
        self.plannedTrainingID = plannedTrainingID
        self.hostUsername = hostUsername
        self.hostPictureURL = hostPictureURL
        self.status = status
        self.contentData = contentData
    }
}

extension TrainingInvitationRecord {
    /// `nil` if the stored data can't be read.
    var content: InvitationContent? {
        try? JSONDecoder().decode(InvitationContent.self, from: contentData)
    }
}
