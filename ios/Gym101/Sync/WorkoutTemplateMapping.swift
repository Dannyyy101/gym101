import Foundation

/// Converts between stored workout templates and the API types.
enum WorkoutTemplateMapping {
    /// The editable fields of a stored template, as sent to the server.
    static func fields(of record: WorkoutTemplateRecord) -> Components.Schemas.WorkoutTemplateFields {
        Components.Schemas.WorkoutTemplateFields(
            exercises: record.exercises.map(apiExercise), name: record.name, originId: record.originID?.apiValue
        )
    }

    /// A new stored template from the server's version. `nil` if the server sent an invalid id.
    static func makeRecord(from template: Components.Schemas.WorkoutTemplate) -> WorkoutTemplateRecord? {
        guard let id = UUID(uuidString: template.value2.id) else { return nil }
        let record = WorkoutTemplateRecord(id: id, name: "", exercises: [], pendingChange: nil)
        apply(template, to: record)
        return record
    }

    /// Overwrites a stored template with the server's version.
    static func apply(_ template: Components.Schemas.WorkoutTemplate, to record: WorkoutTemplateRecord) {
        record.name = template.value1.name
        record.originID = template.value1.originId.flatMap(UUID.init(uuidString:))
        record.exercises = template.value1.exercises.compactMap(exerciseValue)
        applyServerFields(template, to: record)
    }

    /// Takes over the fields only the server sets.
    static func applyServerFields(_ template: Components.Schemas.WorkoutTemplate, to record: WorkoutTemplateRecord) {
        record.creatorID = UUID(uuidString: template.value2.creatorId)
        record.version = template.value2.version
        record.createdAt = template.value2.createdAt
        record.updatedAt = template.value2.updatedAt
    }

    private static func apiExercise(_ exercise: TemplateExerciseValue) -> Components.Schemas.TemplateExercise {
        Components.Schemas.TemplateExercise(exerciseId: exercise.exerciseID.apiValue, sets: exercise.sets.map(apiSet))
    }

    private static func apiSet(_ set: TemplateSetValue) -> Components.Schemas.TemplateSet {
        Components.Schemas.TemplateSet(
            distanceMeters: set.distanceMeters,
            durationSeconds: set.durationSeconds.map(Int32.init),
            reps: set.reps.map(Int32.init),
            restSeconds: set.restSeconds.map(Int32.init),
            side: set.side.map { .init(value2: $0) },
            weightKg: set.weightKg
        )
    }

    /// `nil` if the server sent an invalid exercise id.
    private static func exerciseValue(_ exercise: Components.Schemas.TemplateExercise) -> TemplateExerciseValue? {
        guard let exerciseID = UUID(uuidString: exercise.exerciseId) else { return nil }
        return TemplateExerciseValue(exerciseID: exerciseID, sets: exercise.sets.map(setValue))
    }

    private static func setValue(_ set: Components.Schemas.TemplateSet) -> TemplateSetValue {
        TemplateSetValue(
            side: set.side.map { $0.value1?.rawValue ?? $0.value2 ?? "" },
            reps: set.reps.map(Int.init),
            weightKg: set.weightKg,
            durationSeconds: set.durationSeconds.map(Int.init),
            distanceMeters: set.distanceMeters,
            restSeconds: set.restSeconds.map(Int.init)
        )
    }
}
