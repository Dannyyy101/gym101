import SwiftData
import SwiftUI

struct TrainingPage: View {
    @Query(filter: ExerciseRecord.visible) private var exercises: [ExerciseRecord]

    var body: some View {
        TabNavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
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
        }
    }

    private var exercisesCard: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                SectionLabel("Library")
                Text("Exercises")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundStyle(AppColor.text)
                Text(exercises.count == 1 ? "1 exercise" : "\(exercises.count) exercises")
                    .font(.system(size: 14))
                    .foregroundStyle(AppColor.textMuted)
            }
            Spacer()
            Image(systemName: "chevron.right")
                .font(.system(size: 15, weight: .semibold))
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
