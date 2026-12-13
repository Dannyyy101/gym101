import Foundation
import HealthKit
import SwiftData

/// Posts the runs, rides and swims that were added to Apple Health to the Feed, and removes
/// those deleted there (decision 0082). Only workouts that end after the first upload on this
/// device are posted.
actor EnduranceFeedUploader: ModelActor {
    nonisolated let modelContainer: ModelContainer
    nonisolated let modelExecutor: any ModelExecutor
    private let store: HealthStore
    private let service: EnduranceFeedService

    init(modelContainer: ModelContainer, store: HealthStore, client: Client) {
        self.modelContainer = modelContainer
        self.modelExecutor = DefaultSerialModelExecutor(modelContext: ModelContext(modelContainer))
        self.store = store
        service = EnduranceFeedService(client: client)
    }

    /// Uploads what changed since the last complete upload. If a request fails, the anchor is
    /// not moved, so the next upload tries the rest again.
    func upload() async throws {
        let state = try uploadState()
        let changes = try await store.changes(
            of: .workout, matching: Self.predicate(since: state.postsSince), since: try anchor(of: state)
        )
        try await post(EnduranceWorkout.workouts(from: changes.added))
        try await remove(changes.deleted)
        state.anchorData = try NSKeyedArchiver.archivedData(withRootObject: changes.anchor, requiringSecureCoding: true)
        try modelContext.save()
    }

    private func post(_ workouts: [EnduranceWorkout]) async throws {
        for workout in workouts {
            try await service.post(workout)
            if try posted(id: workout.id) == nil {
                modelContext.insert(PostedEnduranceWorkout(id: workout.id))
            }
            try modelContext.save()
        }
    }

    /// Only workouts this device posted are removed.
    private func remove(_ ids: [UUID]) async throws {
        for id in ids {
            guard let record = try posted(id: id) else { continue }
            try await service.remove(workoutID: id.apiValue)
            modelContext.delete(record)
            try modelContext.save()
        }
    }

    /// The state, created with the current time as the start of posting on the first upload.
    private func uploadState() throws -> EnduranceUploadState {
        if let state = try modelContext.fetch(FetchDescriptor<EnduranceUploadState>()).first {
            return state
        }
        let state = EnduranceUploadState(postsSince: .now)
        modelContext.insert(state)
        try modelContext.save()
        return state
    }

    private func anchor(of state: EnduranceUploadState) throws -> HKQueryAnchor? {
        guard let data = state.anchorData else { return nil }
        return try NSKeyedUnarchiver.unarchivedObject(ofClass: HKQueryAnchor.self, from: data)
    }

    private func posted(id: UUID) throws -> PostedEnduranceWorkout? {
        try modelContext.fetch(FetchDescriptor(predicate: #Predicate<PostedEnduranceWorkout> { $0.id == id })).first
    }

    /// Runs, rides and swims that end at or after `date`.
    private static func predicate(since date: Date) -> NSPredicate {
        let sports = NSCompoundPredicate(orPredicateWithSubpredicates: EnduranceSport.allCases.map {
            HKQuery.predicateForWorkouts(with: $0.activityType)
        })
        let recent = HKQuery.predicateForSamples(withStart: date, end: nil)
        return NSCompoundPredicate(andPredicateWithSubpredicates: [sports, recent])
    }
}
