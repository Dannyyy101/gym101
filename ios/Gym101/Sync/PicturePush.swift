import Foundation
import SwiftData

extension SyncWorker {
    /// Sends the profile picture URL to the API when it differs from the one sent last, so
    /// friends see it (decision 0055). Without a picture nothing is sent. A URL the API refuses
    /// counts as sent, so it isn't sent again with every sync.
    func sendPictureIfChanged(_ pictureURL: URL?) async throws {
        let context = ModelContext(modelContainer)
        guard let pictureURL, let account = try context.fetch(FetchDescriptor<LocalAccount>()).first,
              account.sentPictureURL != pictureURL.absoluteString else { return }
        switch try await client.setPicture(body: .json(.init(pictureUrl: pictureURL.absoluteString))) {
        case .noContent, .unprocessableContent:
            account.sentPictureURL = pictureURL.absoluteString
            try context.save()
        default:
            throw PicturePushError.unexpectedResponse
        }
    }
}

enum PicturePushError: Error {
    case unexpectedResponse
}
