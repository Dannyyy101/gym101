import SwiftData
import SwiftUI

/// A friend's planned training the user is invited to: accept or decline it, and start it.
/// Accepting copies the friend's template to the user's own ones (decision 0064).
struct InvitedTrainingPage: View {
    let route: InvitedTrainingRoute
    /// Without a predicate, like on the template page (decision 0028).
    @Query private var invitations: [TrainingInvitationRecord]
    @Query private var templates: [WorkoutTemplateRecord]
    @Query private var exercises: [ExerciseRecord]
    @Environment(AuthSession.self) private var auth
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Environment(SyncCoordinator.self) private var sync
    @State private var hasFailed = false

    var body: some View {
        ScrollView {
            if let invitation, let content = invitation.content,
               let occurrence = content.schedule.occurrence(originallyOn: route.originalDate),
               let template = content.template(occurrence.templateID) {
                VStack(alignment: .leading, spacing: 28) {
                    PlannedTrainingHeader(
                        name: copy(of: template)?.name ?? template.name, day: occurrence.date,
                        detail: "With @\(invitation.hostUsername) · Repeats: "
                            + RecurrenceSummary.of(content.schedule.recurrence)
                    )
                    actions(invitation: invitation, occurrence: occurrence, template: template)
                    RoutineList(entries: copy(of: template)?.exercises ?? startingExercises(of: template))
                }
                .padding(.vertical, 8)
            }
        }
        .scrollIndicators(.hidden)
        .pageBackground()
        .navigationBarTitleDisplayMode(.inline)
        .alert("Something Went Wrong", isPresented: $hasFailed) {
            Button("OK") {}
        } message: {
            Text("Check your connection and try again.")
        }
    }

    @ViewBuilder
    private func actions(
        invitation: TrainingInvitationRecord, occurrence: ScheduledOccurrence, template: InvitationContent.Template
    ) -> some View {
        if invitation.status == "accepted" {
            if occurrence.date == .today {
                StartWorkoutButton { try start(template) }
                    .disabled(template.exercises.isEmpty)
            }
            DestructiveRowButton(title: "Decline Invitation") { respond(accepting: false) }
        } else {
            Button("Accept") { respond(accepting: true) }
                .buttonStyle(PrimaryButtonStyle())
            DestructiveRowButton(title: "Decline") { respond(accepting: false) }
        }
    }

    private var invitation: TrainingInvitationRecord? {
        invitations.first { $0.plannedTrainingID == route.plannedTrainingID }
    }

    private func copy(of template: InvitationContent.Template) -> WorkoutTemplateRecord? {
        TemplateOrigin(of: template).template(in: templates)
    }

    /// The exercises as the user's copy would start out.
    private func startingExercises(of template: InvitationContent.Template) -> [TemplateExerciseValue] {
        StartingValues.apply(to: template.exercises, lookup: ExerciseLookup(exercises))
    }

    /// Starts the user's copy, which is made now if it is missing.
    private func start(_ template: InvitationContent.Template) throws {
        let copy = try copier.copy(template)
        try WorkoutStarter.start(copy, in: modelContext)
        sync.requestSync()
    }

    private var copier: TemplateCopier {
        TemplateCopier(context: modelContext)
    }

    /// Copies the templates of an accepted invitation that the user doesn't have yet. Syncs first,
    /// so copies made on other devices are known.
    private func copyTemplates(_ templates: [InvitationContent.Template]) async throws {
        await sync.sync()
        for template in templates {
            try copier.copy(template)
        }
        sync.requestSync()
    }

    /// Answers the invitation, which for a series counts for all its trainings. Declining goes
    /// back, as the training leaves the calendar.
    private func respond(accepting: Bool) {
        let client = APIClientFactory.makeClient(tokenProvider: auth.tokenProvider)
        let service = TrainingInvitationService(client: client)
        let invitedTemplates = invitation?.content?.templates ?? []
        Task {
            do {
                try await service.respond(to: route.plannedTrainingID, accepting: accepting)
                if accepting {
                    try await copyTemplates(invitedTemplates)
                }
                await InvitationRefresher(service: service, context: modelContext).refresh()
                if !accepting {
                    dismiss()
                }
            } catch {
                hasFailed = true
            }
        }
    }
}
