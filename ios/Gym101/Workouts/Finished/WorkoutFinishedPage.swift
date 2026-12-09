import SwiftData
import SwiftUI

/// Shown right after a workout was finished: confirms it was saved and shows its training data.
struct WorkoutFinishedPage: View {
    let workout: WorkoutRecord
    let onDone: () -> Void
    /// Without a predicate; `ExerciseLookup` skips deleted ones (decision 0028).
    @Query private var exercises: [ExerciseRecord]

    var body: some View {
        ZStack {
            content
            ConfettiView()
        }
        .pageBackground()
    }

    private var content: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(spacing: 20) {
                    header
                    totals
                    liftComparison
                    exerciseList
                }
                .padding(20)
            }
            .scrollIndicators(.hidden)
            Button("Done", action: onDone)
                .buttonStyle(PrimaryButtonStyle())
                .padding(20)
        }
    }

    private var header: some View {
        VStack(spacing: 10) {
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 64))
                .foregroundStyle(AppColor.recoveryHigh)
            Text("Workout complete")
                .font(.system(size: 26, weight: .bold))
                .foregroundStyle(AppColor.text)
            Text("\(workout.name) was saved.")
                .font(.system(size: 15))
                .foregroundStyle(AppColor.textMuted)
        }
        .padding(.top, 24)
    }

    private var totals: some View {
        let summary = FinishedWorkoutTotals(workout)
        return HStack(spacing: 12) {
            total("Time", Duration.seconds(Int(summary.duration)).formatted(.units(allowed: [.hours, .minutes, .seconds], width: .narrow, maximumUnitCount: 2)))
            total("Sets", "\(summary.setCount)")
            total("Volume", Measurement(value: summary.volumeKg, unit: UnitMass.kilograms).formatted(.measurement(width: .abbreviated, usage: .asProvided, numberFormatStyle: .number.precision(.fractionLength(0)))))
        }
    }

    /// Only for workouts that lifted enough to show a number.
    @ViewBuilder
    private var liftComparison: some View {
        let comparison = LiftComparison(volumeKg: FinishedWorkoutTotals(workout).volumeKg, object: .gorilla)
        if comparison.hasNumber {
            LiftComparisonCard(comparison: comparison)
        }
    }

    private func total(_ label: String, _ value: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            SectionLabel(label)
            Text(value)
                .font(.system(size: 17, weight: .bold))
                .foregroundStyle(AppColor.text)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
        }
        .card()
    }

    private var exerciseList: some View {
        let lookup = ExerciseLookup(exercises)
        return VStack(alignment: .leading, spacing: 10) {
            SectionLabel("Exercises")
            ForEach(workout.exercises.indices, id: \.self) { index in
                let entry = workout.exercises[index]
                HStack {
                    Text(lookup.name(of: entry.exerciseID))
                        .foregroundStyle(AppColor.text)
                    Spacer()
                    Text(entry.sets.count == 1 ? "1 set" : "\(entry.sets.count) sets")
                        .foregroundStyle(AppColor.textMuted)
                }
                .font(.system(size: 15))
                .card()
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
