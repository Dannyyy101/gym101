import SwiftUI

/// The top of an exercise card in a template: an icon, the exercise name, and below it the
/// equipment and number of sets. `accessory` sits on the right, e.g. a menu.
struct ExerciseCardHeader<Accessory: View>: View {
    let name: String
    /// `nil` if the exercise was deleted.
    let exercise: ExerciseRecord?
    let setCount: Int
    @ViewBuilder let accessory: () -> Accessory

    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: "dumbbell.fill")
                .font(.system(size: 20))
                .foregroundStyle(AppColor.accent)
                .frame(width: 52, height: 52)
                .background(AppColor.line, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
            VStack(alignment: .leading, spacing: 3) {
                Text(name)
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(AppColor.text)
                Text(subtitle)
                    .font(.system(size: 14))
                    .foregroundStyle(AppColor.textMuted)
            }
            Spacer(minLength: 0)
            accessory()
        }
    }

    private var subtitle: String {
        let sets = setCount == 1 ? "1 set" : "\(setCount) sets"
        guard let exercise else { return sets }
        return "\(Equipment.displayName(of: exercise.equipmentValue)) · \(sets)"
    }
}

extension ExerciseCardHeader where Accessory == EmptyView {
    init(name: String, exercise: ExerciseRecord?, setCount: Int) {
        self.init(name: name, exercise: exercise, setCount: setCount) { EmptyView() }
    }
}
