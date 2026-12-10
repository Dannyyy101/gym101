import Foundation

/// Converts between stored planned trainings and the API types.
enum PlannedTrainingMapping {
    /// The editable fields of a stored planned training, as sent to the server. `nil` if the
    /// stored data can't be read.
    static func fields(of record: PlannedTrainingRecord) -> Components.Schemas.PlannedTrainingFields? {
        guard let schedule = record.schedule else { return nil }
        return Components.Schemas.PlannedTrainingFields(
            continuesId: record.continuesID?.apiValue,
            date: schedule.date.apiValue,
            exceptions: schedule.exceptions.map(apiException),
            recurrence: schedule.recurrence.map(RecurrenceMapping.apiRecurrence),
            templateId: schedule.templateID.apiValue
        )
    }

    /// A new stored planned training from the server's version. `nil` if it can't be read.
    static func makeRecord(from training: Components.Schemas.PlannedTraining) -> PlannedTrainingRecord? {
        guard let id = UUID(uuidString: training.value2.id) else { return nil }
        let record = PlannedTrainingRecord(id: id, scheduleData: Data(), continuesID: nil, pendingChange: nil)
        apply(training, to: record)
        return record.schedule == nil ? nil : record
    }

    /// Overwrites a stored planned training with the server's version.
    static func apply(_ training: Components.Schemas.PlannedTraining, to record: PlannedTrainingRecord) {
        if let schedule = schedule(of: training.value1), let data = try? JSONEncoder().encode(schedule) {
            record.scheduleData = data
        }
        record.continuesID = training.value1.continuesId.flatMap(UUID.init(uuidString:))
        applyServerFields(training, to: record)
    }

    /// Takes over the fields only the server sets.
    static func applyServerFields(_ training: Components.Schemas.PlannedTraining, to record: PlannedTrainingRecord) {
        record.creatorID = UUID(uuidString: training.value2.creatorId)
        record.version = training.value2.version
        record.createdAt = training.value2.createdAt
        record.updatedAt = training.value2.updatedAt
    }

    /// `nil` if the server sent a value this app version can't read.
    static func schedule(of fields: Components.Schemas.PlannedTrainingFields) -> TrainingSchedule? {
        guard let templateID = UUID(uuidString: fields.templateId),
              let date = CalendarDay(apiValue: fields.date) else { return nil }
        let recurrence = fields.recurrence.flatMap(RecurrenceMapping.recurrence)
        guard (recurrence == nil) == (fields.recurrence == nil) else { return nil }
        let exceptions = (fields.exceptions ?? []).compactMap(exception)
        return TrainingSchedule(templateID: templateID, date: date, recurrence: recurrence, exceptions: exceptions)
    }

    private static func apiException(_ exception: TrainingSchedule.Exception) -> Components.Schemas.OccurrenceException {
        Components.Schemas.OccurrenceException(
            date: exception.date.apiValue,
            replacement: exception.replacement.map {
                .init(date: $0.date.apiValue, templateId: $0.templateID.apiValue)
            }
        )
    }

    private static func exception(_ exception: Components.Schemas.OccurrenceException) -> TrainingSchedule.Exception? {
        guard let date = CalendarDay(apiValue: exception.date) else { return nil }
        return TrainingSchedule.Exception(date: date, replacement: exception.replacement.flatMap(replacement))
    }

    private static func replacement(
        _ replacement: Components.Schemas.OccurrenceReplacement
    ) -> TrainingSchedule.Replacement? {
        guard let date = CalendarDay(apiValue: replacement.date),
              let templateID = UUID(uuidString: replacement.templateId) else { return nil }
        return TrainingSchedule.Replacement(date: date, templateID: templateID)
    }
}
