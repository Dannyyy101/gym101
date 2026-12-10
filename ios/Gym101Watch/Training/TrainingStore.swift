import Foundation
import Observation

/// The training running on the watch (decision 0061). Every change made here is sent to the
/// iPhone; changes from the iPhone are taken over if they are newer.
@MainActor
@Observable
final class TrainingStore {
    /// The running training, `nil` if none runs.
    private(set) var state: TrainingState?
    @ObservationIgnored private let link: TrainingLink
    @ObservationIgnored private let workoutSession: WorkoutSession
    @ObservationIgnored private let file = TrainingFile()
    @ObservationIgnored private let ended = EndedTrainings()

    init(link: TrainingLink, workoutSession: WorkoutSession) {
        self.link = link
        self.workoutSession = workoutSession
        state = file.load()
    }

    // MARK: Changes on the watch

    /// Starts the template, unless a training already runs.
    func start(_ template: StartableTemplate, exercises: [ExerciseSummary]) {
        guard state == nil else { return }
        let training = RunningTraining(startingNow: template)
        let ids = Set(training.exercises.map(\.exerciseID))
        changeLocally(TrainingState(
            training: training, status: .running, changedAt: .now, exercises: exercises.filter { ids.contains($0.id) }
        ))
    }

    /// Changes the running training, e.g. checks off a set.
    func update(_ change: (inout RunningTraining) -> Void) {
        guard var state else { return }
        change(&state.training)
        state.changedAt = .now
        changeLocally(state)
    }

    /// Saves the checked-off sets as a workout on the iPhone and the workout to Apple Health.
    /// Without a checked-off set, it discards the training.
    func finish() {
        guard let state else { return }
        endLocally(state.training.completedSetCount > 0 ? .finished : .discarded)
    }

    func discard() {
        endLocally(.discarded)
    }

    private func changeLocally(_ newState: TrainingState) {
        keep(newState)
        link.send(newState)
    }

    private func endLocally(_ status: TrainingStatus) {
        guard var state else { return }
        state.status = status
        state.changedAt = .now
        ended.insert(state.training.id)
        keep(nil)
        link.send(state)
        endWorkoutSession(saving: status == .finished)
    }

    // MARK: Changes on the iPhone

    func receive(_ incoming: TrainingState) {
        let current = state.map { (id: $0.training.id, changedAt: $0.changedAt) }
        guard TrainingMerge.accepts(incoming, current: current, ended: ended) else { return }
        if incoming.status == .running {
            takeOver(incoming)
        } else {
            end(incoming)
        }
    }

    /// Shows the training running on the iPhone. Another training running here is replaced.
    private func takeOver(_ incoming: TrainingState) {
        if let state, state.training.id != incoming.training.id {
            ended.insert(state.training.id)
            endWorkoutSession(saving: false)
        }
        keep(incoming)
    }

    /// Ends the training that ended on the iPhone; Apple Health gets it if it was finished. Without
    /// a training here, a session the iPhone started for it before it arrived ends too.
    private func end(_ incoming: TrainingState) {
        ended.insert(incoming.training.id)
        if let state, state.training.id != incoming.training.id { return }
        keep(nil)
        endWorkoutSession(saving: incoming.status == .finished)
    }

    // MARK: Helpers

    private func keep(_ newState: TrainingState?) {
        state = newState
        file.save(newState)
    }

    private func endWorkoutSession(saving: Bool) {
        workoutSession.end(saving: saving)
    }
}
