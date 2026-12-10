import Foundation
import SwiftData

/// The exercises as Apple Watch shows them (decision 0061).
@MainActor
enum ExerciseSummaries {
    /// The stored exercises with these ids. Deleted or unknown ones are missing; Apple Watch shows
    /// them as deleted.
    static func fetch(for ids: Set<UUID>, in context: ModelContext) throws -> [ExerciseSummary] {
        let descriptor = FetchDescriptor<ExerciseRecord>(predicate: ExerciseRecord.visible)
        return try context.fetch(descriptor)
            .filter { ids.contains($0.id) }
            .map { ExerciseSummary(id: $0.id, name: $0.name, trackingType: $0.trackingTypeValue) }
    }
}
