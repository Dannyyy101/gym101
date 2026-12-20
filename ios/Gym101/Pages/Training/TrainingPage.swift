import SwiftData
import SwiftUI

/// The Training page: a tab per sport above the calendar that all sports share (decisions 0063 and
/// 0081). Strength shows the templates and exercises; runs, rides and swims come from Apple Health.
/// Pulling down reloads those workouts and the received invitations (decision 0090).
struct TrainingPage: View {
    @Query(filter: ExerciseRecord.visible) private var exercises: [ExerciseRecord]
    @Environment(\.healthStore) private var healthStore
    @Environment(\.scenePhase) private var scenePhase
    @Environment(AuthSession.self) private var auth
    @Environment(\.modelContext) private var modelContext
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
            .refreshable { await refresh() }
            .exerciseDestinations()
            .workoutTemplateDestinations()
            .planningDestinations()
            .enduranceDestinations()
        }
        .environment(enduranceModel)
        .task {
            await healthStore.requestAccess()
            await enduranceModel.load(from: healthStore)
        }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active {
                Task { await enduranceModel.load(from: healthStore) }
            }
        }
    }

    /// Reloads the workouts from Apple Health and the invitations at the same time.
    private func refresh() async {
        async let workouts: Void = enduranceModel.load(from: healthStore)
        async let invitations: Void = refreshInvitations()
        _ = await (workouts, invitations)
    }

    private func refreshInvitations() async {
        let client = APIClientFactory.makeClient(tokenProvider: auth.tokenProvider)
        await InvitationRefresher(service: .init(client: client), context: modelContext).refresh()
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
