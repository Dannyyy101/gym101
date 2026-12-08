import Foundation

/// Converts between stored exercises and the API types.
enum ExerciseMapping {
    /// The editable fields of a stored exercise, as sent to the server.
    static func fields(of record: ExerciseRecord) -> Components.Schemas.ExerciseFields {
        Components.Schemas.ExerciseFields(
            bodyParts: record.bodyParts.map { load in
                Components.Schemas.BodyPartLoad(bodyPart: .init(value2: load.bodyPart), intensity: Int32(load.intensity))
            },
            categoryId: record.categoryID.apiValue,
            description: record.details,
            equipment: .init(value2: record.equipmentValue),
            instructions: record.instructions,
            name: record.name,
            trackingType: .init(value2: record.trackingTypeValue),
            unilateral: record.unilateral
        )
    }

    /// A new stored exercise from the server's version. `nil` if the server sent an invalid id.
    static func makeRecord(from exercise: Components.Schemas.Exercise) -> ExerciseRecord? {
        guard let id = UUID(uuidString: exercise.value2.id),
              let categoryID = UUID(uuidString: exercise.value1.categoryId) else {
            return nil
        }
        let record = ExerciseRecord(
            id: id, name: "", details: nil, categoryID: categoryID, trackingTypeValue: "", equipmentValue: "",
            unilateral: false, bodyParts: [], instructions: nil, pendingChange: nil
        )
        apply(exercise, to: record)
        return record
    }

    /// Overwrites a stored exercise with the server's version.
    static func apply(_ exercise: Components.Schemas.Exercise, to record: ExerciseRecord) {
        applyEditableFields(exercise.value1, to: record)
        applyServerFields(exercise, to: record)
    }

    /// Takes over the fields only the server sets.
    static func applyServerFields(_ exercise: Components.Schemas.Exercise, to record: ExerciseRecord) {
        record.creatorID = exercise.value2.creatorId.flatMap(UUID.init(uuidString:))
        record.version = exercise.value2.version
        record.createdAt = exercise.value2.createdAt
        record.updatedAt = exercise.value2.updatedAt
    }

    private static func applyEditableFields(_ fields: Components.Schemas.ExerciseFields, to record: ExerciseRecord) {
        record.name = fields.name
        record.details = fields.description
        if let categoryID = UUID(uuidString: fields.categoryId) {
            record.categoryID = categoryID
        }
        record.trackingTypeValue = fields.trackingType.value1?.rawValue ?? fields.trackingType.value2 ?? ""
        record.equipmentValue = fields.equipment.value1?.rawValue ?? fields.equipment.value2 ?? ""
        record.unilateral = fields.unilateral
        record.bodyParts = fields.bodyParts.map(bodyPartLoad)
        record.instructions = fields.instructions
    }

    private static func bodyPartLoad(_ load: Components.Schemas.BodyPartLoad) -> BodyPartLoadValue {
        BodyPartLoadValue(
            bodyPart: load.bodyPart.value1?.rawValue ?? load.bodyPart.value2 ?? "",
            intensity: Int(load.intensity)
        )
    }
}
