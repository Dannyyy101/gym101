import SwiftData

/// Changes or removes occurrences of a series, like the Apple Calendar app: only this one, or this
/// and all future ones.
@MainActor
enum SeriesEditor {
    /// Moves one occurrence or trains another template that day.
    static func changeOccurrence(
        _ occurrence: ScheduledOccurrence, of record: PlannedTrainingRecord,
        to replacement: TrainingSchedule.Replacement, in context: ModelContext
    ) throws {
        guard let schedule = record.schedule else { return }
        let changed = schedule.replacingOccurrence(originallyOn: occurrence.originalDate, with: replacement)
        try PlannedTrainingStore.update(record, to: changed, in: context)
    }

    /// Replaces the series from this occurrence on. The part before it stays as it was; the new
    /// part continues it, so the invited friends stay invited.
    static func changeFuture(
        from occurrence: ScheduledOccurrence, of record: PlannedTrainingRecord,
        to newSchedule: TrainingSchedule, in context: ModelContext
    ) throws {
        guard let schedule = record.schedule else { return }
        guard schedule.hasOccurrence(before: occurrence.originalDate) else {
            try PlannedTrainingStore.update(record, to: newSchedule, in: context)
            return
        }
        try PlannedTrainingStore.update(record, to: schedule.ending(before: occurrence.originalDate), in: context)
        try PlannedTrainingStore.create(newSchedule, continuing: record.id, in: context)
    }

    static func removeOccurrence(
        _ occurrence: ScheduledOccurrence, of record: PlannedTrainingRecord, in context: ModelContext
    ) throws {
        guard let schedule = record.schedule else { return }
        let changed = schedule.removingOccurrence(originallyOn: occurrence.originalDate)
        try PlannedTrainingStore.update(record, to: changed, in: context)
    }

    /// Removes this occurrence and all later ones.
    static func removeFuture(
        from occurrence: ScheduledOccurrence, of record: PlannedTrainingRecord, in context: ModelContext
    ) throws {
        guard let schedule = record.schedule else { return }
        guard schedule.hasOccurrence(before: occurrence.originalDate) else {
            try PlannedTrainingStore.delete(record, in: context)
            return
        }
        try PlannedTrainingStore.update(record, to: schedule.ending(before: occurrence.originalDate), in: context)
    }
}
