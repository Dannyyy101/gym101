import SwiftUI

/// A template in the list: its name and "6 exercises · 12 sets", like on the iPhone.
struct TemplateRow: View {
    let template: StartableTemplate

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(template.name)
                .font(.headline)
                .lineLimit(2)
            Text(summary)
                .font(.footnote)
                .foregroundStyle(.secondary)
        }
    }

    private var summary: String {
        let exerciseCount = template.exercises.count
        let setCount = template.exercises.reduce(0) { $0 + SetNumbering.setCount(sides: $1.sets.map(\.side)) }
        let exercisesText = exerciseCount == 1 ? "1 exercise" : "\(exerciseCount) exercises"
        let setsText = setCount == 1 ? "1 set" : "\(setCount) sets"
        return "\(exercisesText) · \(setsText)"
    }
}
