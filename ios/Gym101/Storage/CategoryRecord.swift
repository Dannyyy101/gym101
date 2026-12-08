import Foundation
import SwiftData

/// A category stored on the device. Categories are only changed on the server.
@Model
final class CategoryRecord {
    @Attribute(.unique) var id: UUID
    var name: String
    var version: Int64

    init(id: UUID, name: String, version: Int64) {
        self.id = id
        self.name = name
        self.version = version
    }
}
