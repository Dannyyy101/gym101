import Foundation
import SwiftData

/// How far the runs, rides and swims of Apple Health have been posted to the Feed (decision
/// 0082). At most one.
@Model
final class EnduranceUploadState {
    /// Only workouts that end at or after this time are posted: the first upload on this device
    /// for this account.
    var postsSince: Date
    /// The Apple Health query anchor of the last complete upload, archived. `nil` before the
    /// first one.
    var anchorData: Data?

    init(postsSince: Date) {
        self.postsSince = postsSince
    }
}
