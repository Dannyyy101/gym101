import SwiftData
import SwiftUI

/// One of the user's planned trainings on one day: start it, edit it, invite friends, or remove it.
/// For a series, removing asks whether only this one or all future ones are meant.
struct PlannedTrainingPage: View {
    let route: PlannedTrainingRoute
    /// Without predicates, like on the template page (decision 0028).
    @Query private var plans: [PlannedTrainingRecord]
    @Query private var templates: [WorkoutTemplateRecord]
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Environment(SyncCoordinator.self) private var sync
    @State private var isEditing = false
    @State private var isConfirmingRemoval = false

    var body: some View {
        ScrollView {
            if let plan, let occurrence, let template = template(occurrence.templateID) {
                content(plan: plan, occurrence: occurrence, template: template)
            }
        }
        .scrollIndicators(.hidden)
        .pageBackground()
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button("Edit") { isEditing = true }
            }
        }
        .sheet(isPresented: $isEditing, onDismiss: leaveIfGone) {
            if let plan, let occurrence {
                PlanTrainingSheet(plan: plan, occurrence: occurrence)
            }
        }
    }

    private func content(
        plan: PlannedTrainingRecord, occurrence: ScheduledOccurrence, template: WorkoutTemplateRecord
    ) -> some View {
        VStack(alignment: .leading, spacing: 28) {
            PlannedTrainingHeader(
                name: template.name, day: occurrence.date,
                detail: "Repeats: \(RecurrenceSummary.of(plan.schedule?.recurrence))"
            )
            if occurrence.date == .today {
                StartWorkoutButton { try WorkoutStarter.start(template, in: modelContext) }
                    .disabled(template.exercises.isEmpty)
            }
            InviteesCard(plannedTrainingID: plan.id)
            RoutineList(entries: template.exercises)
            DestructiveRowButton(title: "Remove Training") { isConfirmingRemoval = true }
                .confirmationDialog("Remove this training?", isPresented: $isConfirmingRemoval) {
                    removalButtons(plan: plan, occurrence: occurrence)
                }
        }
        .padding(.vertical, 8)
    }

    @ViewBuilder
    private func removalButtons(plan: PlannedTrainingRecord, occurrence: ScheduledOccurrence) -> some View {
        if plan.schedule?.recurrence == nil {
            Button("Remove Training", role: .destructive) {
                remove { try PlannedTrainingStore.delete(plan, in: modelContext) }
            }
        } else {
            Button("Remove This Training Only", role: .destructive) {
                remove { try SeriesEditor.removeOccurrence(occurrence, of: plan, in: modelContext) }
            }
            Button("Remove All Future Trainings", role: .destructive) {
                remove { try SeriesEditor.removeFuture(from: occurrence, of: plan, in: modelContext) }
            }
        }
    }

    private var plan: PlannedTrainingRecord? {
        plans.first { $0.id == route.plannedTrainingID && $0.pendingChange != .delete }
    }

    private var occurrence: ScheduledOccurrence? {
        plan?.schedule?.occurrence(originallyOn: route.originalDate)
    }

    private func template(_ id: UUID) -> WorkoutTemplateRecord? {
        templates.first { $0.id == id && $0.pendingChange != .delete }
    }

    private func remove(_ change: () throws -> Void) {
        do {
            try change()
            sync.requestSync()
            dismiss()
        } catch {
            assertionFailure("Removing the training failed: \(error)")
        }
    }

    /// Goes back when the edit sheet ended this occurrence, e.g. by splitting the series.
    private func leaveIfGone() {
        if occurrence == nil {
            dismiss()
        }
    }
}
