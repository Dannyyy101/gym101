import Foundation

/// Converts between stored workouts and the API types.
enum WorkoutMapping {
    /// The editable fields of a stored workout, as sent to the server.
    static func fields(of record: WorkoutRecord) -> Components.Schemas.WorkoutFields {
        Components.Schemas.WorkoutFields(
            endedAt: record.endedAt,
            exercises: record.exercises.map(apiExercise),
            name: record.name,
            startedAt: record.startedAt,
            templateId: record.templateID?.apiValue
        )
    }

    /// A new stored workout from the server's version. `nil` if the server sent an invalid id.
    static func makeRecord(from workout: Components.Schemas.Workout) -> WorkoutRecord? {
        guard let id = UUID(uuidString: workout.value2.id) else { return nil }
        let record = WorkoutRecord(
            id: id, templateID: nil, name: "", startedAt: .now, endedAt: .now, exercises: [], pendingChange: nil
        )
        apply(workout, to: record)
        return record
    }

    /// Overwrites a stored workout with the server's version.
    static func apply(_ workout: Components.Schemas.Workout, to record: WorkoutRecord) {
        record.templateID = workout.value1.templateId.flatMap(UUID.init(uuidString:))
        record.name = workout.value1.name
        record.startedAt = workout.value1.startedAt
        record.endedAt = workout.value1.endedAt
        record.exercises = workout.value1.exercises.compactMap(exerciseValue)
        applyServerFields(workout, to: record)
    }

    /// Takes over the fields only the server sets.
    static func applyServerFields(_ workout: Components.Schemas.Workout, to record: WorkoutRecord) {
        record.creatorID = UUID(uuidString: workout.value2.creatorId)
        record.version = workout.value2.version
        record.createdAt = workout.value2.createdAt
        record.updatedAt = workout.value2.updatedAt
    }

    private static func apiExercise(_ exercise: WorkoutExerciseValue) -> Components.Schemas.WorkoutExercise {
        Components.Schemas.WorkoutExercise(exerciseId: exercise.exerciseID.apiValue, sets: exercise.sets.map(apiSet))
    }

    private static func apiSet(_ set: WorkoutSetValue) -> Components.Schemas.WorkoutSet {
        Components.Schemas.WorkoutSet(
            distanceMeters: set.distanceMeters,
            durationSeconds: set.durationSeconds.map(Int32.init),
            reps: set.reps.map(Int32.init),
            side: set.side.map { .init(value2: $0) },
            weightKg: set.weightKg
        )
    }

    /// `nil` if the server sent an invalid exercise id.
    private static func exerciseValue(_ exercise: Components.Schemas.WorkoutExercise) -> WorkoutExerciseValue? {
        guard let exerciseID = UUID(uuidString: exercise.exerciseId) else { return nil }
        return WorkoutExerciseValue(exerciseID: exerciseID, sets: exercise.sets.map(setValue))
    }

    private static func setValue(_ set: Components.Schemas.WorkoutSet) -> WorkoutSetValue {
        WorkoutSetValue(
            side: set.side.map { $0.value1?.rawValue ?? $0.value2 ?? "" },
            reps: set.reps.map(Int.init),
            weightKg: set.weightKg,
            durationSeconds: set.durationSeconds.map(Int.init),
            distanceMeters: set.distanceMeters
        )
    }
}
