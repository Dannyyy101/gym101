import Foundation
import OSLog
import SwiftData

/// Keeps the running workout the same on iPhone and Apple Watch (decision 0061): sends every
/// change made here and takes over the changes made on Apple Watch. A workout finished on Apple
/// Watch is saved here, where the sync sends it to the server.
@MainActor
final class PhoneTrainingSync {
    private let link: TrainingLink
    private let context: ModelContext
    private let syncCoordinator: SyncCoordinator
    private let ended = EndedTrainings()
    private let logger = Logger(subsystem: "com.gym101.Gym101", category: "TrainingLink")
    /// The training as last taken over from Apple Watch. The change that causes here is not sent back.
    private var lastReceived: RunningTraining?

    init(link: TrainingLink, modelContainer: ModelContainer, syncCoordinator: SyncCoordinator) {
        self.link = link
        context = modelContainer.mainContext
        self.syncCoordinator = syncCoordinator
    }

    /// Takes over the states received from Apple Watch from now on.
    func start() {
        link.onState = { [weak self] in self?.receive($0) }
    }

    // MARK: Changes on this device

    /// Sends the running workout after it was started or changed here.
    func trainingChanged(_ training: RunningTraining) {
        if training == lastReceived {
            lastReceived = nil
            return
        }
        guard let record = activeWorkout(), record.id == training.id else { return }
        let now = Date.now
        record.changedAt = now
        send(training, status: .running, changedAt: now)
    }

    /// Tells Apple Watch that the workout ended here, finished or discarded.
    func trainingEnded(_ training: RunningTraining) {
        guard !ended.contains(training.id) else { return }
        ended.insert(training.id)
        let status: TrainingStatus = hasFinishedWorkout(training.id) ? .finished : .discarded
        send(training, status: status, changedAt: .now)
    }

    private func send(_ training: RunningTraining, status: TrainingStatus, changedAt: Date) {
        let ids = Set(training.exercises.map(\.exerciseID))
        let exercises = (try? ExerciseSummaries.fetch(for: ids, in: context)) ?? []
        link.send(TrainingState(training: training, status: status, changedAt: changedAt, exercises: exercises))
    }

    // MARK: Changes on Apple Watch

    private func receive(_ state: TrainingState) {
        let active = activeWorkout()
        let current = active.map { (id: $0.id, changedAt: $0.changedAt ?? .distantPast) }
        guard TrainingMerge.accepts(state, current: current, ended: ended) else { return }
        do {
            switch state.status {
            case .running: try takeOver(state, replacing: active)
            case .finished: try save(state, active: active)
            case .discarded: try discard(state.training, active: active)
            }
        } catch {
            logger.error("Taking over the training from Apple Watch failed: \(error.localizedDescription)")
        }
    }

    /// Shows the training running on Apple Watch. Another workout running here is replaced.
    private func takeOver(_ state: TrainingState, replacing active: ActiveWorkoutRecord?) throws {
        let record: ActiveWorkoutRecord
        if let active, active.id == state.training.id {
            record = active
            record.apply(state.training)
        } else {
            if let active {
                ended.insert(active.id)
                context.delete(active)
            }
            record = ActiveWorkoutRecord(state.training)
            context.insert(record)
        }
        record.changedAt = state.changedAt
        lastReceived = state.training
        try context.save()
    }

    /// Saves the training finished on Apple Watch as a workout, once.
    private func save(_ state: TrainingState, active: ActiveWorkoutRecord?) throws {
        let training = state.training
        guard !hasFinishedWorkout(training.id), training.completedSetCount > 0 else {
            return try discard(training, active: active)
        }
        ended.insert(training.id)
        let record = active.flatMap { $0.id == training.id ? $0 : nil } ?? insertedRecord(training)
        record.apply(training)
        _ = try WorkoutFinisher.finish(record, endedAt: state.changedAt, in: context)
        syncCoordinator.requestSync()
    }

    private func discard(_ training: RunningTraining, active: ActiveWorkoutRecord?) throws {
        ended.insert(training.id)
        if let active, active.id == training.id {
            try WorkoutFinisher.discard(active, in: context)
        }
    }

    // MARK: Local data

    private func insertedRecord(_ training: RunningTraining) -> ActiveWorkoutRecord {
        let record = ActiveWorkoutRecord(training)
        context.insert(record)
        return record
    }

    private func activeWorkout() -> ActiveWorkoutRecord? {
        try? context.fetch(FetchDescriptor<ActiveWorkoutRecord>()).first
    }

    private func hasFinishedWorkout(_ id: UUID) -> Bool {
        let descriptor = FetchDescriptor<WorkoutRecord>(predicate: #Predicate { $0.id == id })
        return ((try? context.fetchCount(descriptor)) ?? 0) > 0
    }
}
