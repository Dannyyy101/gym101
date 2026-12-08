import SwiftData
import SwiftUI

/// Creates a new exercise (`exercise == nil`) or edits an existing one.
struct ExerciseFormPage: View {
    let exercise: ExerciseRecord?
    @State private var draft: ExerciseDraft
    @State private var selectedBodyPart: String?
    @State private var isConfirmingDelete = false
    @Query(sort: \CategoryRecord.name) private var categories: [CategoryRecord]
    @Query private var accounts: [LocalAccount]
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Environment(SyncCoordinator.self) private var sync

    init(exercise: ExerciseRecord?) {
        self.exercise = exercise
        _draft = State(initialValue: exercise.map(ExerciseDraft.init(record:)) ?? ExerciseDraft())
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 14) {
                    detailsCard
                    setupCard
                    bodyPartsCard
                    instructionsCard
                    if canDelete {
                        deleteButton
                    }
                }
                .padding(20)
            }
            .scrollIndicators(.hidden)
            .pageBackground()
            .navigationTitle(exercise == nil ? "New Exercise" : "Edit Exercise")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(exercise == nil ? "Add" : "Done", action: save)
                        .disabled(!draft.isValid)
                }
            }
            .onAppear(perform: preselectCategory)
            .confirmationDialog("Delete this exercise?", isPresented: $isConfirmingDelete) {
                Button("Delete Exercise", role: .destructive, action: delete)
            }
        }
    }

    // MARK: - Cards

    private var detailsCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionLabel("Details")
            FormTextField(placeholder: "Name", text: $draft.name)
            RowDivider()
            FormTextField(placeholder: "Description", text: $draft.details, isMultiline: true)
        }
        .card()
    }

    private var setupCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionLabel("Setup")
            categoryRow
            RowDivider()
            FormPickerRow(title: "Tracking", selection: $draft.trackingTypeValue) {
                options(TrackingType.allCases.map { ($0.rawValue, $0.displayName) }, current: draft.trackingTypeValue)
            }
            RowDivider()
            FormPickerRow(title: "Equipment", selection: $draft.equipmentValue) {
                options(Equipment.allCases.map { ($0.rawValue, $0.displayName) }, current: draft.equipmentValue)
            }
            RowDivider()
            Toggle("Track Each Side Separately", isOn: $draft.unilateral)
                .font(.system(size: 15))
                .foregroundStyle(AppColor.text)
                .tint(AppColor.accent)
        }
        .card()
    }

    @ViewBuilder
    private var categoryRow: some View {
        if categories.isEmpty {
            Text("Categories load with the next sync.")
                .font(.system(size: 15))
                .foregroundStyle(AppColor.textMuted)
        } else {
            FormPickerRow(title: "Category", selection: $draft.categoryID) {
                ForEach(categories) { category in
                    Text(category.name).tag(Optional(category.id))
                }
            }
        }
    }

    private var bodyPartsCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionLabel("Body Parts")
            Text("Tap a muscle to add it, then set how strongly it's worked.")
                .font(.system(size: 13))
                .foregroundStyle(AppColor.textMuted)
            BodyMapView(intensities: draft.intensities, selectedBodyPart: selectedBodyPart, onTap: tapBodyPart)
                .frame(maxWidth: .infinity)
                .frame(height: 300)
            ForEach(BodyPart.sortedValues(draft.intensities.keys), id: \.self) { bodyPart in
                BodyPartIntensityRow(
                    bodyPart: bodyPart,
                    intensity: intensityBinding(bodyPart),
                    isSelected: bodyPart == selectedBodyPart,
                    onRemove: { removeBodyPart(bodyPart) }
                )
            }
        }
        .card()
    }

    private var instructionsCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionLabel("Instructions")
            FormTextField(placeholder: "Step-by-step instructions", text: $draft.instructions, isMultiline: true)
        }
        .card()
    }

    /// Only the creator of an existing exercise may delete it.
    private var canDelete: Bool {
        exercise?.canBeDeleted(by: accounts.first?.serverUserID) ?? false
    }

    private var deleteButton: some View {
        DestructiveRowButton(title: "Delete Exercise") {
            isConfirmingDelete = true
        }
        .padding(.top, 8)
    }

    // MARK: - Helpers

    /// Picker options for an enum field. A value this app version doesn't know stays selectable.
    @ViewBuilder
    private func options(_ known: [(value: String, name: String)], current: String) -> some View {
        ForEach(known, id: \.value) { option in
            Text(option.name).tag(option.value)
        }
        if !known.contains(where: { $0.value == current }) {
            Text("Unknown").tag(current)
        }
    }

    private func intensityBinding(_ bodyPart: String) -> Binding<Int> {
        Binding(
            get: { draft.intensities[bodyPart] ?? 1 },
            set: { draft.intensities[bodyPart] = $0 }
        )
    }

    /// Adds the body part with a medium intensity, or selects it if it's already added.
    private func tapBodyPart(_ bodyPart: String) {
        if draft.intensities[bodyPart] == nil {
            draft.intensities[bodyPart] = 3
        }
        selectedBodyPart = bodyPart
    }

    private func removeBodyPart(_ bodyPart: String) {
        draft.intensities[bodyPart] = nil
        if selectedBodyPart == bodyPart {
            selectedBodyPart = nil
        }
    }

    private func preselectCategory() {
        if draft.categoryID == nil {
            draft.categoryID = categories.first?.id
        }
    }

    private func save() {
        do {
            if let exercise {
                try ExerciseStore.update(exercise, from: draft, in: modelContext)
            } else {
                try ExerciseStore.create(from: draft, in: modelContext)
            }
            sync.requestSync()
            dismiss()
        } catch {
            assertionFailure("Saving the exercise failed: \(error)")
        }
    }

    private func delete() {
        guard let exercise else { return }
        do {
            try ExerciseStore.delete(exercise, in: modelContext)
            sync.requestSync()
            dismiss()
        } catch {
            assertionFailure("Deleting the exercise failed: \(error)")
        }
    }
}
