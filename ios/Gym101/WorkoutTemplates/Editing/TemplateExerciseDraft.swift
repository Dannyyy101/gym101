import Foundation

/// An exercise in the template form with its sets. The id only identifies the row while editing,
/// because the same exercise may appear more than once.
struct TemplateExerciseDraft: Identifiable {
    let id = UUID()
    var exerciseID: UUID
    var sets: [TemplateSetDraft]

    init(exerciseID: UUID, sets: [TemplateSetValue]) {
        self.exerciseID = exerciseID
        self.sets = sets.map { TemplateSetDraft(value: $0) }
    }

    /// A newly added exercise starts with one empty set; an exercise tracked per side with one
    /// empty row for the left and one for the right side.
    init(exerciseID: UUID, perSide: Bool) {
        let sides: [String?] = perSide ? [SetSide.left.rawValue, SetSide.right.rawValue] : [nil]
        self.init(exerciseID: exerciseID, sets: sides.map { TemplateSetValue(side: $0) })
    }

    /// The side of every set row, in order.
    var sides: [String?] {
        sets.map(\.value.side)
    }

    /// The number of sets; a set of an exercise tracked per side has a row per side.
    var setCount: Int {
        SetNumbering.setCount(sides: sides)
    }

    /// Adds a set with the values of the last one, so equal sets are entered only once. For an
    /// exercise tracked per side, the last row of every side is copied.
    mutating func addSet() {
        let copies = SetNumbering.lastIndexOfEachSide(sides: sides).map { TemplateSetDraft(value: sets[$0].value) }
        sets.append(contentsOf: copies.isEmpty ? [TemplateSetDraft(value: TemplateSetValue())] : copies)
    }

    /// Deletes the set the row belongs to, with the rows of all its sides.
    mutating func deleteSet(containing id: UUID) {
        guard let index = sets.firstIndex(where: { $0.id == id }) else { return }
        let indices = Set(SetNumbering.indicesOfSet(containing: index, sides: sides))
        sets = sets.enumerated().filter { !indices.contains($0.offset) }.map(\.element)
    }

    var value: TemplateExerciseValue {
        TemplateExerciseValue(exerciseID: exerciseID, sets: sets.map(\.value))
    }
}
