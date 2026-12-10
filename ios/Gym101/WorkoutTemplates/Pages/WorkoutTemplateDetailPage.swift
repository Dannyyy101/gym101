import SwiftData
import SwiftUI

/// One workout template: a header with its name and size, then its routine: every exercise as a
/// card with its sets as a table (weight, reps, rest). "Start Workout" starts it as the running
/// workout (decision 0031), with or without Apple Watch if one is paired (decision 0062); "Edit"
/// opens the form.
struct WorkoutTemplateDetailPage: View {
    let template: WorkoutTemplateRecord
    /// Without a predicate: this page is a navigation destination and is created anew with
    /// every update of the list. A `@Query` with a predicate then fetches again each time and
    /// updates the list, which never stops (decision 0028). `ExerciseLookup` skips deleted ones.
    @Query private var exercises: [ExerciseRecord]
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @State private var isEditing = false
    @State private var isChoosingDevice = false
    private let watchApp = WatchAppLauncher()

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 28) {
                header
                startButton
                routine
            }
            .padding(.vertical, 8)
        }
        .scrollIndicators(.hidden)
        .pageBackground()
        .navigationTitle(template.name)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(removing: .title)
        .sheet(isPresented: $isEditing, onDismiss: leaveIfDeleted) {
            WorkoutTemplateFormPage(template: template)
        }
    }

    private var header: some View {
        VStack(spacing: 10) {
            Image(systemName: "figure.strengthtraining.traditional")
                .font(AppFont.iconLarge)
                .foregroundStyle(AppColor.accent)
                .frame(width: 68, height: 68)
                .overlay(Circle().stroke(AppColor.accent.opacity(0.6), style: StrokeStyle(lineWidth: 2, dash: [5, 5])))
                .padding(.bottom, 4)
            Text(template.name)
                .font(AppFont.displayLarge)
                .foregroundStyle(AppColor.text)
                .multilineTextAlignment(.center)
            Text(template.summary)
                .font(AppFont.headline)
                .foregroundStyle(AppColor.textMuted)
        }
        .frame(maxWidth: .infinity)
    }

    private var startButton: some View {
        Button("Start Workout", action: requestStart)
            .buttonStyle(PrimaryButtonStyle())
            .disabled(template.exercises.isEmpty)
            .confirmationDialog("Start Workout", isPresented: $isChoosingDevice) {
                Button("Start with Apple Watch", action: startWithWatch)
                Button("Start Without Apple Watch", action: start)
            }
    }

    private var routine: some View {
        VStack(alignment: .leading, spacing: 14) {
            routineTitle
            if template.exercises.isEmpty {
                Text("No exercises yet. Tap Edit to add some.")
                    .font(AppFont.body)
                    .foregroundStyle(AppColor.textMuted)
                    .card()
            }
            ForEach(Array(template.exercises.enumerated()), id: \.offset) { _, entry in
                TemplateExerciseCard(
                    entry: entry,
                    name: lookup.name(of: entry.exerciseID),
                    exercise: lookup.exercise(entry.exerciseID)
                )
            }
        }
    }

    private var routineTitle: some View {
        HStack {
            Text("Routine")
                .font(AppFont.displayMedium)
                .foregroundStyle(AppColor.text)
            Spacer()
            Button {
                isEditing = true
            } label: {
                Label("Edit", systemImage: "pencil")
                    .font(AppFont.bodyStrong)
                    .foregroundStyle(AppColor.text)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 10)
                    .background(AppColor.surface, in: Capsule())
            }
            .buttonStyle(.plain)
        }
    }

    private var lookup: ExerciseLookup {
        ExerciseLookup(exercises)
    }

    /// Asks whether to use Apple Watch if one with the watch app is paired, otherwise starts.
    private func requestStart() {
        if watchApp.isAvailable {
            isChoosingDevice = true
        } else {
            start()
        }
    }

    private func startWithWatch() {
        start()
        watchApp.launch()
    }

    private func start() {
        do {
            try WorkoutStarter.start(template, in: modelContext)
        } catch {
            assertionFailure("Starting the workout failed: \(error)")
        }
    }

    /// Goes back to the list when the template was deleted in the edit sheet.
    private func leaveIfDeleted() {
        if template.isDeleted || template.modelContext == nil || template.pendingChange == .delete {
            dismiss()
        }
    }
}
