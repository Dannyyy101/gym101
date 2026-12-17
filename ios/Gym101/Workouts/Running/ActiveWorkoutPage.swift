import SwiftData
import SwiftUI

/// The running workout: the time since it started, every exercise as a card whose sets are
/// checked off one by one, and the rest timer at the bottom. "Finish" saves the checked-off
/// sets; unchecked ones are discarded after asking (decision 0031). "Add Exercise" adds another
/// exercise at the end (decision 0084). Sets and exercises can be deleted (decision 0088).
struct ActiveWorkoutPage: View {
    let workout: ActiveWorkoutRecord
    let onFinished: (WorkoutRecord) -> Void
    /// Without a predicate; `ExerciseLookup` skips deleted ones (decision 0028).
    @Query private var exercises: [ExerciseRecord]
    @Environment(\.modelContext) private var modelContext
    @Environment(SyncCoordinator.self) private var sync
    @State private var isConfirmingFinish = false
    @State private var isConfirmingDiscard = false
    @State private var isPickingExercise = false

    var body: some View {
        VStack(spacing: 0) {
            ActiveWorkoutHeader(
                name: workout.name,
                startedAt: workout.startedAt,
                onFinish: requestFinish,
                onDiscard: { isConfirmingDiscard = true }
            )
            RowDivider()
            cards
        }
        .pageBackground()
        .confirmationDialog(finishQuestion, isPresented: $isConfirmingFinish, titleVisibility: .visible) {
            finishActions
        }
        .confirmationDialog("Discard this workout?", isPresented: $isConfirmingDiscard) {
            Button("Discard Workout", role: .destructive, action: discard)
        }
        .sheet(isPresented: $isPickingExercise) {
            ExercisePickerPage(onSelect: addExercise)
        }
    }

    private var cards: some View {
        ScrollView {
            VStack(spacing: 20) {
                ForEach(workout.exercises, id: \.id) { entry in
                    let exerciseID = entry.exerciseID
                    ActiveExerciseCard(
                        entry: binding(to: entry),
                        name: lookup.name(of: exerciseID),
                        exercise: lookup.exercise(exerciseID),
                        onSetCompleted: { startRest(seconds: $0, after: exerciseID) },
                        onDeleteSet: { deleteSet($0, of: entry) },
                        onRemove: { remove(entry) }
                    )
                }
                addExerciseButton
            }
            .padding(20)
        }
        .swipeableSets()
        .scrollIndicators(.hidden)
        .scrollDismissesKeyboard(.interactively)
        .safeAreaInset(edge: .bottom) {
            restTimerBar
        }
    }

    private var addExerciseButton: some View {
        Button {
            isPickingExercise = true
        } label: {
            Label("Add Exercise", systemImage: "plus")
                .font(AppFont.bodyStrong)
                .foregroundStyle(AppColor.accent)
                .frame(maxWidth: .infinity)
                .card()
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    @ViewBuilder
    private var restTimerBar: some View {
        if let endsAt = workout.restEndsAt, let exerciseID = workout.restExerciseID {
            RestTimerBar(endsAt: endsAt, exerciseName: lookup.name(of: exerciseID), onSkip: workout.skipRest)
        }
    }

    private var finishQuestion: String {
        if workout.completedSetCount == 0 {
            return "No set is checked off yet."
        }
        let count = workout.uncompletedSetCount
        return count == 1
            ? "1 set isn't checked off and won't be saved."
            : "\(count) sets aren't checked off and won't be saved."
    }

    @ViewBuilder
    private var finishActions: some View {
        if workout.completedSetCount == 0 {
            Button("Discard Workout", role: .destructive, action: discard)
        } else {
            Button("Finish Workout", action: finish)
        }
    }

    private var lookup: ExerciseLookup {
        ExerciseLookup(exercises)
    }

    /// Finishes right away if every set is checked off, otherwise asks first.
    private func requestFinish() {
        if workout.uncompletedSetCount == 0 && workout.completedSetCount > 0 {
            finish()
        } else {
            isConfirmingFinish = true
        }
    }

    /// The exercise for editing. A card that is still on screen while its exercise is removed
    /// keeps the last values.
    private func binding(to entry: ActiveExerciseValue) -> Binding<ActiveExerciseValue> {
        Binding(
            get: { workout.exercise(withID: entry.id) ?? entry },
            set: { workout.update($0) }
        )
    }

    private func addExercise(_ id: UUID) {
        guard let exercise = lookup.exercise(id) else { return }
        do {
            try WorkoutExerciseAdder.add(exercise, to: workout, in: modelContext)
        } catch {
            assertionFailure("Adding the exercise failed: \(error)")
        }
    }

    private func deleteSet(_ setID: UUID, of entry: ActiveExerciseValue) {
        withAnimation { workout.deleteSet(containing: setID, of: entry) }
    }

    private func remove(_ entry: ActiveExerciseValue) {
        withAnimation { workout.remove(entry) }
    }

    private func startRest(seconds: Int?, after exerciseID: UUID) {
        guard let seconds, seconds > 0 else { return }
        workout.startRest(seconds: seconds, after: exerciseID)
    }

    private func finish() {
        do {
            let finished = try WorkoutFinisher.finish(workout, in: modelContext)
            onFinished(finished)
            sync.requestSync()
        } catch {
            assertionFailure("Finishing the workout failed: \(error)")
        }
    }

    private func discard() {
        do {
            try WorkoutFinisher.discard(workout, in: modelContext)
        } catch {
            assertionFailure("Discarding the workout failed: \(error)")
        }
    }
}
