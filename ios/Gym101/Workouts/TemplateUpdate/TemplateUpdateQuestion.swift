import SwiftData
import SwiftUI

/// Asks whether the sets and exercises added in a finished workout should be added to its
/// template (decision 0084).
struct TemplateUpdateQuestion: ViewModifier {
    /// `false` while another view covers this one, as the alert couldn't be shown.
    let isActive: Bool
    @Query private var questions: [TemplateUpdateRecord]
    @Query(filter: WorkoutTemplateRecord.visible) private var templates: [WorkoutTemplateRecord]
    @Environment(\.modelContext) private var modelContext
    @Environment(SyncCoordinator.self) private var sync

    func body(content: Content) -> some View {
        content.alert("Update Template?", isPresented: isPresented, presenting: openQuestion) { open in
            Button("Update Template") { accept(open) }
            Button("Keep Original", role: .cancel) { decline(open) }
        } message: { open in
            Text("You added sets or exercises during your workout. Add them to the template “\(open.template.name)” too?")
        }
    }

    private struct OpenQuestion {
        let question: TemplateUpdateRecord
        let template: WorkoutTemplateRecord
    }

    /// The first question whose template still exists.
    private var openQuestion: OpenQuestion? {
        for question in questions {
            if let template = templates.first(where: { $0.id == question.templateID }) {
                return OpenQuestion(question: question, template: template)
            }
        }
        return nil
    }

    /// Closes once the question is answered, which both buttons do.
    private var isPresented: Binding<Bool> {
        Binding(get: { isActive && openQuestion != nil }, set: { _ in })
    }

    private func accept(_ open: OpenQuestion) {
        do {
            try TemplateUpdateStore.accept(open.question, for: open.template, in: modelContext)
            sync.requestSync()
        } catch {
            assertionFailure("Updating the template failed: \(error)")
        }
    }

    private func decline(_ open: OpenQuestion) {
        do {
            try TemplateUpdateStore.decline(open.question, in: modelContext)
        } catch {
            assertionFailure("Keeping the template failed: \(error)")
        }
    }
}

extension View {
    /// Asks the open question about updating a template over this view (see `TemplateUpdateQuestion`).
    func templateUpdateQuestion(isActive: Bool = true) -> some View {
        modifier(TemplateUpdateQuestion(isActive: isActive))
    }
}
