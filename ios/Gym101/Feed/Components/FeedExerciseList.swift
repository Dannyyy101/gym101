import SwiftUI

/// The exercises of a workout in the feed with their number of sets.
struct FeedExerciseList: View {
    let exercises: [Components.Schemas.WorkoutExercise]
    let lookup: ExerciseLookup

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            ForEach(exercises.indices, id: \.self) { index in
                row(exercises[index])
            }
        }
    }

    private func row(_ exercise: Components.Schemas.WorkoutExercise) -> some View {
        HStack {
            Text(name(of: exercise))
                .foregroundStyle(AppColor.text)
                .lineLimit(1)
            Spacer()
            Text(exercise.sets.count == 1 ? "1 set" : "\(exercise.sets.count) sets")
                .foregroundStyle(AppColor.textMuted)
        }
        .font(.system(size: 15))
    }

    private func name(of exercise: Components.Schemas.WorkoutExercise) -> String {
        guard let id = UUID(uuidString: exercise.exerciseId) else { return "Deleted Exercise" }
        return lookup.name(of: id)
    }
}
