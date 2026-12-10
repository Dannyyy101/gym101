import SwiftData
import SwiftUI

/// Plans a training on a day and invites friends to it, or edits one occurrence of a planned
/// training. Saving a series asks whether only this training or all future ones are meant.
struct PlanTrainingSheet: View {
    private let plan: PlannedTrainingRecord?
    private let occurrence: ScheduledOccurrence?
    private let originalRecurrence: RecurrenceDraft
    @State private var templateID: UUID?
    @State private var date: Date
    @State private var recurrence: RecurrenceDraft
    @State private var isChoosingScope = false
    @State private var invitedIDs: Set<String> = []
    @State private var isInviting = false
    @State private var hasInvitingFailed = false
    @Environment(AuthSession.self) private var auth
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
                    if plan == nil {
                        friendsRow
                    }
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
                        .disabled(isInviting)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(plan == nil ? "Add" : "Done", action: requestSave)
                        .disabled(templateID == nil || isInviting)
                        .confirmationDialog("This training repeats.", isPresented: $isChoosingScope) {
                            scopeButtons
                        }
                }
            }
            .alert("Invitations Not Sent", isPresented: $hasInvitingFailed) {
                Button("OK") { dismiss() }
            } message: {
                Text("The training is planned. Check your connection and invite your friends on its page.")
            }
        }
        .interactiveDismissDisabled(isInviting)
    }

    private var friendsRow: some View {
        NavigationLink {
            FriendSelectionPage(selection: $invitedIDs)
        } label: {
            HStack {
                Text("Invite Friends")
                    .font(AppFont.body)
                    .foregroundStyle(AppColor.text)
                Spacer()
                Text(invitedIDs.isEmpty ? "None" : "\(invitedIDs.count)")
                    .font(AppFont.body)
                    .foregroundStyle(AppColor.textMuted)
                Image(systemName: "chevron.right")
                    .font(AppFont.iconSmall)
                    .foregroundStyle(AppColor.textMuted)
            }
            .card()
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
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
            createAndInvite()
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

    private func createAndInvite() {
        guard let templateID else { return }
        do {
            let id = try PlannedTrainingStore.create(schedule(templateID: templateID), in: modelContext)
            sendInvitations(to: id)
        } catch {
            assertionFailure("Saving the planned training failed: \(error)")
        }
    }

    /// Closes the sheet once the selected friends are invited.
    private func sendInvitations(to plannedTrainingID: UUID) {
        guard !invitedIDs.isEmpty else {
            sync.requestSync()
            dismiss()
            return
        }
        isInviting = true
        let client = APIClientFactory.makeClient(tokenProvider: auth.tokenProvider)
        let sender = InvitationSender(service: .init(client: client), sync: sync)
        Task {
            do {
                try await sender.invite(invitedIDs, to: plannedTrainingID)
                dismiss()
            } catch {
                hasInvitingFailed = true
            }
        }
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
