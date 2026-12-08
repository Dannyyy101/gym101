import Foundation

/// The values of the exercise form, before they are saved.
struct ExerciseDraft {
    var name = ""
    var details = ""
    var categoryID: UUID?
    var trackingTypeValue = TrackingType.weightReps.rawValue
    var equipmentValue = Equipment.barbell.rawValue
    var unilateral = false
    /// Body part API value → intensity from 1 to 5.
    var intensities: [String: Int] = [:]
    var instructions = ""

    init() {}

    init(record: ExerciseRecord) {
        name = record.name
        details = record.details ?? ""
        categoryID = record.categoryID
        trackingTypeValue = record.trackingTypeValue
        equipmentValue = record.equipmentValue
        unilateral = record.unilateral
        intensities = record.intensities
        instructions = record.instructions ?? ""
    }

    /// The same rules the server checks, so saved exercises are never rejected.
    var isValid: Bool {
        !trimmed(name).isEmpty && categoryID != nil
    }

    /// Writes the draft into a stored exercise.
    func apply(to record: ExerciseRecord) {
        guard let categoryID else { return }
        record.name = trimmed(name)
        record.details = nonEmpty(details)
        record.categoryID = categoryID
        record.trackingTypeValue = trackingTypeValue
        record.equipmentValue = equipmentValue
        record.unilateral = unilateral
        record.bodyParts = bodyParts()
        record.instructions = nonEmpty(instructions)
    }

    private func bodyParts() -> [BodyPartLoadValue] {
        BodyPart.sortedValues(intensities.keys).map { BodyPartLoadValue(bodyPart: $0, intensity: intensities[$0] ?? 1) }
    }

    private func trimmed(_ text: String) -> String {
        text.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private func nonEmpty(_ text: String) -> String? {
        let value = trimmed(text)
        return value.isEmpty ? nil : value
    }
}
