import Foundation
import SwiftData

extension SyncWorker {
    /// Replaces the stored categories with the server's.
    func pullCategories() async throws {
        let categories = try await client.listCategories().ok.body.json
        let serverIDs = Set(categories.compactMap { UUID(uuidString: $0.id) })
        try deleteCategories(notIn: serverIDs)
        for category in categories {
            try store(category)
        }
        try modelContext.save()
    }

    private func deleteCategories(notIn ids: Set<UUID>) throws {
        for record in try modelContext.fetch(FetchDescriptor<CategoryRecord>()) where !ids.contains(record.id) {
            modelContext.delete(record)
        }
    }

    private func store(_ category: Components.Schemas.Category) throws {
        guard let id = UUID(uuidString: category.id) else { return }
        let descriptor = FetchDescriptor<CategoryRecord>(predicate: #Predicate { $0.id == id })
        if let existing = try modelContext.fetch(descriptor).first {
            existing.name = category.name
            existing.version = category.version
        } else {
            modelContext.insert(CategoryRecord(id: id, name: category.name, version: category.version))
        }
    }
}
