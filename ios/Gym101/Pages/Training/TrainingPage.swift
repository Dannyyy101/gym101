import SwiftData
import SwiftUI

/// The Training page: a tab per sport above the calendar that all sports share (decisions 0063 and
/// 0081). Strength shows the templates and exercises; runs, rides and swims come from Apple Health.
struct TrainingPage: View {
    @Query(filter: ExerciseRecord.visible) private var exercises: [ExerciseRecord]
    @Environment(\.healthStore) private var healthStore
    @Environment(\.scenePhase) private var scenePhase
    @State private var sport = TrainingSport.strength
    @State private var enduranceModel = EnduranceWorkoutModel()

    var body: some View {
        TabNavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    TrainingSportPicker(selection: $sport)
                    TrainingStreakRow()
                    TrainingPlanningSection(enduranceWorkouts: enduranceModel.workouts)
                        .padding(.bottom, 14)
                    sportContent
                }
                .padding(.vertical, 8)
            }
            .scrollIndicators(.hidden)
            .pageBackground()
            .navigationTitle("Training")
            .profileAvatarToolbar()
            .navigationBarTitleDisplayMode(.large)
            .refreshable { await enduranceModel.load(from: healthStore) }
            .exerciseDestinations()
            .workoutTemplateDestinations()
            .planningDestinations()
            .enduranceDestinations()
        }
        .environment(enduranceModel)
        .task {
            await healthStore.requestReadAccess()
            await enduranceModel.load(from: healthStore)
        }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active {
                Task { await enduranceModel.load(from: healthStore) }
            }
        }
    }

    @ViewBuilder
    private var sportContent: some View {
        if let enduranceSport = sport.enduranceSport {
            EnduranceOverview(sport: enduranceSport, workouts: enduranceModel.workouts(of: enduranceSport))
        } else {
            strengthContent
        }
    }

    private var strengthContent: some View {
        VStack(alignment: .leading, spacing: 20) {
            TemplateShelf()
                .padding(.bottom, 14)
            NavigationLink(value: ExerciseListRoute()) {
                exercisesCard
            }
            .buttonStyle(.plain)
        }
    }

    private var exercisesCard: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                SectionLabel("Library")
                Text("Exercises")
                    .font(AppFont.displaySmall)
                    .foregroundStyle(AppColor.text)
                Text(exercises.count == 1 ? "1 exercise" : "\(exercises.count) exercises")
                    .font(AppFont.subheadline)
                    .foregroundStyle(AppColor.textMuted)
            }
            Spacer()
            Image(systemName: "chevron.right")
                .font(AppFont.iconSmall)
                .foregroundStyle(AppColor.textMuted)
        }
        .card()
        .contentShape(Rectangle())
    }
}

#Preview {
    TrainingPage()
        .previewEnvironment()
}
