import Foundation

/// A workout template as Apple Watch starts it: its sets already prefilled with the values of the
/// last time, like the iPhone starts it (decisions 0031 and 0061).
struct StartableTemplate: Codable, Hashable, Identifiable {
    var id: UUID
    var name: String
    var exercises: [TemplateExerciseValue]
}
