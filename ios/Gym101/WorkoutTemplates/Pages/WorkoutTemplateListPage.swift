import SwiftData
import SwiftUI

/// The user's workout templates, ordered by name. Pull down to sync, tap + to create one, swipe
/// left to delete one.
struct WorkoutTemplateListPage: View {
    @Query(filter: WorkoutTemplateRecord.visible, sort: \WorkoutTemplateRecord.name)
    private var templates: [WorkoutTemplateRecord]
    @Environment(\.modelContext) private var modelContext
    @Environment(SyncCoordinator.self) private var sync
    @Environment(AuthSession.self) private var auth
    @State private var isCreating = false

    var body: some View {
        List {
            if case .needsSignIn = auth.state {
                signInAgainSection
            }
            templateSection
        }
        .listStyle(.insetGrouped)
        .listSectionSpacing(14)
        .contentMargins(.horizontal, 0, for: .scrollContent)
        .scrollContentBackground(.hidden)
        .scrollIndicators(.hidden)
        .overlay { emptyState }
        .refreshable { await sync.sync() }
        .pageBackground()
        .navigationTitle("Templates")
        .navigationBarTitleDisplayMode(.large)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button("New Template", systemImage: "plus") { isCreating = true }
            }
        }
        .sheet(isPresented: $isCreating) {
            WorkoutTemplateFormPage(template: nil)
        }
    }

    /// Shown in place of the list while there are no templates, like "No Notes" in Notes.
    @ViewBuilder
    private var emptyState: some View {
        if templates.isEmpty {
            ContentUnavailableView(
                "No Templates",
                systemImage: "list.bullet.clipboard",
                description: Text("Tap + to create one.")
            )
        }
    }

    private var signInAgainSection: some View {
        Section {
            SignInAgainRow()
                .cardListRow(.only)
        }
        .listSectionSeparator(.hidden)
    }

    private var templateSection: some View {
        Section {
            ForEach(Array(templates.enumerated()), id: \.element.id) { index, template in
                NavigationLink {
                    WorkoutTemplateDetailPage(template: template)
                } label: {
                    WorkoutTemplateRow(template: template)
                }
                .cardListRow(.of(index: index, count: templates.count))
            }
            .onDelete(perform: delete)
        }
        .listSectionSeparator(.hidden)
    }

    /// Deletes the swiped templates; the sync then deletes them on the server.
    private func delete(at offsets: IndexSet) {
        do {
            for template in offsets.map({ templates[$0] }) {
                try WorkoutTemplateStore.delete(template, in: modelContext)
            }
            sync.requestSync()
        } catch {
            assertionFailure("Deleting the template failed: \(error)")
        }
    }
}

#Preview {
    NavigationStack {
        WorkoutTemplateListPage()
    }
    .previewEnvironment()
}
