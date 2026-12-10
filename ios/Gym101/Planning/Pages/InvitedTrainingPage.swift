import SwiftData
import SwiftUI

/// A friend's planned training the user is invited to: accept or decline it, and start it from the
/// friend's exercises.
struct InvitedTrainingPage: View {
    let route: InvitedTrainingRoute
    /// Without a predicate, like on the template page (decision 0028).
    @Query private var invitations: [TrainingInvitationRecord]
    @Environment(AuthSession.self) private var auth
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @State private var hasFailed = false

    var body: some View {
        ScrollView {
            if let invitation, let content = invitation.content,
               let occurrence = content.schedule.occurrence(originallyOn: route.originalDate),
               let template = content.template(occurrence.templateID) {
                VStack(alignment: .leading, spacing: 28) {
                    PlannedTrainingHeader(
                        name: template.name, day: occurrence.date,
                        detail: "With @\(invitation.hostUsername) · Repeats: "
                            + RecurrenceSummary.of(content.schedule.recurrence)
                    )
                    actions(invitation: invitation, occurrence: occurrence, template: template)
                    RoutineList(entries: template.exercises)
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
                StartWorkoutButton {
                    try WorkoutStarter.start(
                        templateID: template.id, name: template.name, exercises: template.exercises, in: modelContext
                    )
                }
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

    /// Answers the invitation, which for a series counts for all its trainings. Declining goes
    /// back, as the training leaves the calendar.
    private func respond(accepting: Bool) {
        let client = APIClientFactory.makeClient(tokenProvider: auth.tokenProvider)
        let service = TrainingInvitationService(client: client)
        Task {
            do {
                try await service.respond(to: route.plannedTrainingID, accepting: accepting)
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
