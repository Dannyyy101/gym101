import SwiftData
import SwiftUI

/// Picks an exercise to add to a template or the running workout, with search. Tapping an
/// exercise adds it and closes the sheet.
struct ExercisePickerPage: View {
    let onSelect: (UUID) -> Void
    @Query(filter: ExerciseRecord.visible, sort: \ExerciseRecord.name) private var exercises: [ExerciseRecord]
    @Environment(\.dismiss) private var dismiss
    @State private var searchText = ""

    var body: some View {
        NavigationStack {
            List {
                Section {
                    ForEach(Array(matches.enumerated()), id: \.element.id) { index, exercise in
                        Button {
                            onSelect(exercise.id)
                            dismiss()
                        } label: {
                            ExerciseRow(exercise: exercise)
                        }
                        .buttonStyle(.plain)
                        .cardListRow(.of(index: index, count: matches.count))
                    }
                }
                .listSectionSeparator(.hidden)
            }
            .listStyle(.insetGrouped)
            .scrollContentBackground(.hidden)
            .overlay { emptyState }
            .searchable(text: $searchText)
            .pageBackground()
            .navigationTitle("Add Exercise")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
        }
    }

    private var matches: [ExerciseRecord] {
        searchText.isEmpty ? exercises : exercises.filter { $0.name.localizedStandardContains(searchText) }
    }

    @ViewBuilder
    private var emptyState: some View {
        if exercises.isEmpty {
            ContentUnavailableView(
                "No Exercises",
                systemImage: "dumbbell",
                description: Text("Create exercises in the exercise library first.")
            )
        } else if matches.isEmpty {
            ContentUnavailableView.search(text: searchText)
        }
    }
}
