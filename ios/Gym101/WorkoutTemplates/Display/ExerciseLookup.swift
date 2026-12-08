import Foundation

/// The stored exercises by id, to show the exercises a template refers to. Exercises deleted on
/// this device count as deleted.
struct ExerciseLookup {
    private let exercisesByID: [UUID: ExerciseRecord]

    init(_ exercises: [ExerciseRecord]) {
        let visible = exercises.filter { $0.pendingChange != .delete }
        exercisesByID = Dictionary(visible.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })
    }

    /// `nil` if the exercise was deleted or hasn't been synced to this device.
    func exercise(_ id: UUID) -> ExerciseRecord? {
        exercisesByID[id]
    }

    func name(of id: UUID) -> String {
        exercisesByID[id]?.name ?? "Deleted Exercise"
    }
}
