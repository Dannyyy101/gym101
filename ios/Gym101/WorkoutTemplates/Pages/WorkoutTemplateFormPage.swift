import SwiftData
import SwiftUI

/// Creates a new workout template (`template == nil`) or edits an existing one. Every exercise
/// is a card whose sets are edited in place, in the same table as on the detail page. Exercises
/// are added from a picker.
struct WorkoutTemplateFormPage: View {
    let template: WorkoutTemplateRecord?
    @State private var draft: WorkoutTemplateDraft
    @State private var isPickingExercise = false
    @State private var isConfirmingDelete = false
    @Query private var exercises: [ExerciseRecord]
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Environment(SyncCoordinator.self) private var sync

    init(template: WorkoutTemplateRecord?) {
        self.template = template
        _draft = State(initialValue: template.map(WorkoutTemplateDraft.init(record:)) ?? WorkoutTemplateDraft())
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 14) {
                    nameCard
                    ForEach($draft.exercises) { $entry in
                        EditableTemplateExerciseCard(
                            entry: $entry,
                            name: lookup.name(of: entry.exerciseID),
                            exercise: lookup.exercise(entry.exerciseID),
                            onRemove: { removeExercise(entry.id) }
                        )
                    }
                    addExerciseButton
                    if template != nil {
                        deleteButton
                    }
                }
                .padding(20)
            }
            .scrollIndicators(.hidden)
            .scrollDismissesKeyboard(.interactively)
            .pageBackground()
            .navigationTitle(template == nil ? "New Template" : "Edit Template")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(template == nil ? "Add" : "Done", action: save)
                        .disabled(!draft.isValid)
                }
            }
            .sheet(isPresented: $isPickingExercise) {
                ExercisePickerPage(onSelect: addExercise)
            }
            .confirmationDialog("Delete this template?", isPresented: $isConfirmingDelete) {
                Button("Delete Template", role: .destructive, action: delete)
            }
        }
    }

    // MARK: - Cards

    private var nameCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionLabel("Name")
            FormTextField(placeholder: "e.g. Upper Body", text: $draft.name)
        }
        .card()
    }

    private var addExerciseButton: some View {
        Button {
            isPickingExercise = true
        } label: {
            Label("Add Exercise", systemImage: "plus")
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(AppColor.accent)
                .frame(maxWidth: .infinity)
                .card()
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private var deleteButton: some View {
        DestructiveRowButton(title: "Delete Template") {
            isConfirmingDelete = true
        }
        .padding(.top, 8)
    }

    // MARK: - Helpers

    private var lookup: ExerciseLookup {
        ExerciseLookup(exercises)
    }

    /// Adds the exercise with one empty set, with a row per side if it is tracked per side.
    private func addExercise(_ id: UUID) {
        let perSide = lookup.exercise(id)?.unilateral ?? false
        draft.exercises.append(TemplateExerciseDraft(exerciseID: id, perSide: perSide))
    }

    private func removeExercise(_ id: UUID) {
        draft.exercises.removeAll { $0.id == id }
    }

    private func save() {
        do {
            if let template {
                try WorkoutTemplateStore.update(template, from: draft, in: modelContext)
            } else {
                try WorkoutTemplateStore.create(from: draft, in: modelContext)
            }
            sync.requestSync()
            dismiss()
        } catch {
            assertionFailure("Saving the template failed: \(error)")
        }
    }

    private func delete() {
        guard let template else { return }
        do {
            try WorkoutTemplateStore.delete(template, in: modelContext)
            sync.requestSync()
            dismiss()
        } catch {
            assertionFailure("Deleting the template failed: \(error)")
        }
    }
}

#Preview {
    WorkoutTemplateFormPage(template: nil)
        .previewEnvironment()
}
