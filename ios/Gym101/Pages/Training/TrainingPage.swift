import SwiftData
import SwiftUI

struct TrainingPage: View {
    @Query(filter: ExerciseRecord.visible) private var exercises: [ExerciseRecord]

    var body: some View {
        TabNavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    TrainingPlanningSection()
                        .padding(.bottom, 14)
                    TemplateShelf()
                        .padding(.bottom, 14)
                    NavigationLink(value: ExerciseListRoute()) {
                        exercisesCard
                    }
                    .buttonStyle(.plain)
                }
                .padding(.vertical, 8)
            }
            .scrollIndicators(.hidden)
            .pageBackground()
            .navigationTitle("Training")
            .profileAvatarToolbar()
            .navigationBarTitleDisplayMode(.large)
            .exerciseDestinations()
            .workoutTemplateDestinations()
            .planningDestinations()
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
