import Foundation

/// The ids of the trainings that ended on this device or were reported as ended by the other one
/// (decision 0061). A message about one of them that arrives late must not start it again.
struct EndedTrainings {
    /// How many ids are kept; only recent trainings can still have messages on the way.
    private static let limit = 50
    private let defaults: UserDefaults
    private let key = "endedTrainingIDs"

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    func contains(_ id: UUID) -> Bool {
        ids.contains(id.uuidString)
    }

    func insert(_ id: UUID) {
        guard !contains(id) else { return }
        defaults.set(Array((ids + [id.uuidString]).suffix(Self.limit)), forKey: key)
    }

    private var ids: [String] {
        defaults.stringArray(forKey: key) ?? []
    }
}
