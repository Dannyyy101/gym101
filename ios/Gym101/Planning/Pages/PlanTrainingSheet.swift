import SwiftData
import SwiftUI

/// Plans a training on a day, or edits one occurrence of a planned training. Saving a series asks
/// whether only this training or all future ones are meant.
struct PlanTrainingSheet: View {
    private let plan: PlannedTrainingRecord?
    private let occurrence: ScheduledOccurrence?
    private let originalRecurrence: RecurrenceDraft
    @State private var templateID: UUID?
    @State private var date: Date
    @State private var recurrence: RecurrenceDraft
    @State private var isChoosingScope = false
    @Query(filter: WorkoutTemplateRecord.visible, sort: \WorkoutTemplateRecord.name)
    private var templates: [WorkoutTemplateRecord]
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Environment(SyncCoordinator.self) private var sync

    /// Plans a new training on `day`.
    init(day: CalendarDay) {
        plan = nil
        occurrence = nil
        originalRecurrence = RecurrenceDraft()
        _templateID = State(initialValue: nil)
        _date = State(initialValue: day.localDate)
        _recurrence = State(initialValue: originalRecurrence)
    }

    /// Edits `occurrence` of `plan`.
    init(plan: PlannedTrainingRecord, occurrence: ScheduledOccurrence) {
        self.plan = plan
        self.occurrence = occurrence
        originalRecurrence = RecurrenceDraft(plan.schedule?.recurrence)
        _templateID = State(initialValue: occurrence.templateID)
        _date = State(initialValue: occurrence.date.localDate)
        _recurrence = State(initialValue: originalRecurrence)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    trainingCard
                    RecurrenceCard(draft: $recurrence, start: day)
                }
                .padding(20)
            }
            .scrollIndicators(.hidden)
            .pageBackground()
            .navigationTitle(plan == nil ? "Plan Training" : "Edit Training")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(plan == nil ? "Add" : "Done", action: requestSave)
                        .disabled(templateID == nil)
                        .confirmationDialog("This training repeats.", isPresented: $isChoosingScope) {
                            scopeButtons
                        }
                }
            }
        }
    }

    private var trainingCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            if templates.isEmpty {
                Text("Create a template first to plan a training.")
                    .font(AppFont.body)
                    .foregroundStyle(AppColor.textMuted)
            } else {
                FormPickerRow(title: "Template", selection: $templateID) {
                    Text("Choose").tag(UUID?.none)
                    ForEach(templates) { Text($0.name).tag(UUID?.some($0.id)) }
                }
            }
            RowDivider()
            DatePicker("Date", selection: $date, displayedComponents: .date)
                .font(AppFont.body)
                .foregroundStyle(AppColor.text)
        }
        .card()
    }

    /// A changed repeat rule can't apply to a single training, as in Apple Calendar.
    @ViewBuilder
    private var scopeButtons: some View {
        if recurrence == originalRecurrence {
            Button("Save for This Training Only") { save(changeOccurrence) }
        }
        Button("Save for All Future Trainings") { save(changeFuture) }
    }

    private var day: CalendarDay {
        CalendarDay(date: date)
    }

    private func requestSave() {
        guard let plan else {
            save(create)
            return
        }
        if plan.schedule?.recurrence == nil {
            save(replace)
        } else {
            isChoosingScope = true
        }
    }

    private func save(_ change: (UUID) throws -> Void) {
        guard let templateID else { return }
        do {
            try change(templateID)
            sync.requestSync()
            dismiss()
        } catch {
            assertionFailure("Saving the planned training failed: \(error)")
        }
    }

    private func schedule(templateID: UUID) -> TrainingSchedule {
        TrainingSchedule(templateID: templateID, date: day, recurrence: recurrence.recurrence(startingOn: day))
    }

    private func create(templateID: UUID) throws {
        try PlannedTrainingStore.create(schedule(templateID: templateID), in: modelContext)
    }

    private func replace(templateID: UUID) throws {
        guard let plan else { return }
        try PlannedTrainingStore.update(plan, to: schedule(templateID: templateID), in: modelContext)
    }

    private func changeOccurrence(templateID: UUID) throws {
        guard let plan, let occurrence else { return }
        try SeriesEditor.changeOccurrence(
            occurrence, of: plan, to: .init(date: day, templateID: templateID), in: modelContext
        )
    }

    private func changeFuture(templateID: UUID) throws {
        guard let plan, let occurrence else { return }
        try SeriesEditor.changeFuture(
            from: occurrence, of: plan, to: schedule(templateID: templateID), in: modelContext
        )
    }
}
