import SwiftUI

/// The time, heart rate, and energy, the rest timer, and every exercise with its sets. Tapping a
/// set changes its values; its button checks it off. Opens at the first set not checked off yet.
struct TrainingSetsView: View {
    let state: TrainingState
    @Environment(TrainingStore.self) private var store
    @State private var editedSet: EditedSet?

    var body: some View {
        ScrollViewReader { proxy in
            List {
                TrainingMetricsView(training: state.training)
                if let endsAt = state.training.restEndsAt {
                    RestTimerRow(endsAt: endsAt) { store.update { $0.skipRest() } }
                }
                ForEach(state.training.exercises, id: \.exerciseID) { exercise in
                    Section(state.name(of: exercise.exerciseID)) {
                        rows(of: exercise)
                    }
                }
            }
            .onAppear { scrollToNextSet(with: proxy) }
        }
        .sheet(item: $editedSet) { set in
            SetEditorView(setID: set.id, fields: set.fields)
        }
    }

    private func rows(of exercise: ActiveExerciseValue) -> some View {
        let fields = SetField.fields(for: state.exercise(exercise.exerciseID)?.trackingType)
        return ForEach(Array(exercise.sets.enumerated()), id: \.element.id) { index, set in
            TrainingSetRow(
                number: SetSummary.number(SetNumbering.number(at: index, sides: exercise.sides), side: set.values.side),
                summary: SetSummary.text(of: set.values, fields: fields),
                isCompleted: set.isCompleted,
                onEdit: { editedSet = EditedSet(id: set.id, fields: fields) },
                onToggle: { store.update { $0.setCompleted(!set.isCompleted, setID: set.id) } }
            )
            .id(set.id)
        }
    }

    private func scrollToNextSet(with proxy: ScrollViewProxy) {
        let next = state.training.exercises.lazy.flatMap(\.sets).first { !$0.isCompleted }
        if let next {
            proxy.scrollTo(next.id, anchor: .center)
        }
    }
}

/// The set whose values are being changed.
private struct EditedSet: Identifiable {
    let id: UUID
    let fields: [SetField]
}
