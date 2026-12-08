import SwiftData
import SwiftUI

/// All exercises, ordered by name. Pull down to sync, tap + to create one, swipe left to delete
/// one you created.
struct ExerciseListPage: View {
    @Query(filter: ExerciseRecord.visible, sort: \ExerciseRecord.name) private var exercises: [ExerciseRecord]
    @Query private var accounts: [LocalAccount]
    @Environment(\.modelContext) private var modelContext
    @Environment(SyncCoordinator.self) private var sync
    @Environment(AuthSession.self) private var auth
    @State private var isCreating = false

    var body: some View {
        List {
            if case .needsSignIn = auth.state {
                signInAgainSection
            }
            exerciseSection
        }
        .listStyle(.insetGrouped)
        .listSectionSpacing(14)
        .contentMargins(.horizontal, 0, for: .scrollContent)
        .scrollContentBackground(.hidden)
        .scrollIndicators(.hidden)
        .overlay { emptyState }
        .refreshable { await sync.sync() }
        .pageBackground()
        .navigationTitle("Exercises")
        .navigationBarTitleDisplayMode(.large)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button("New Exercise", systemImage: "plus") { isCreating = true }
            }
        }
        .sheet(isPresented: $isCreating) {
            ExerciseFormPage(exercise: nil)
        }
    }

    /// Shown in place of the list while there are no exercises, like "No Notes" in Notes.
    @ViewBuilder
    private var emptyState: some View {
        if exercises.isEmpty {
            ContentUnavailableView(
                "No Exercises",
                systemImage: "dumbbell",
                description: Text("Tap + to create one.")
            )
        }
    }

    private var signInAgainSection: some View {
        Section {
            SignInAgainRow()
                .listRowInsets(EdgeInsets(top: 0, leading: 16, bottom: 0, trailing: 16))
                .listRowBackground(CardRowBackground(position: .only))
        }
        .listSectionSeparator(.hidden)
    }

    private var exerciseSection: some View {
        Section {
            ForEach(Array(exercises.enumerated()), id: \.element.id) { index, exercise in
                NavigationLink {
                    ExerciseDetailPage(exercise: exercise)
                } label: {
                    ExerciseRow(exercise: exercise)
                }
                .listRowInsets(EdgeInsets(top: 0, leading: 16, bottom: 0, trailing: 16))
                .listRowBackground(CardRowBackground(position: .of(index: index, count: exercises.count)))
                .listRowSeparatorTint(AppColor.line)
                .deleteDisabled(!exercise.canBeDeleted(by: accounts.first?.serverUserID))
            }
            .onDelete(perform: delete)
        }
        .listSectionSeparator(.hidden)
    }

    /// Deletes the swiped exercises; the sync then deletes them on the server.
    private func delete(at offsets: IndexSet) {
        do {
            for exercise in offsets.map({ exercises[$0] }) {
                try ExerciseStore.delete(exercise, in: modelContext)
            }
            sync.requestSync()
        } catch {
            assertionFailure("Deleting the exercise failed: \(error)")
        }
    }
}
