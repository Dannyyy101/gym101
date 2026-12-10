/// What the iPhone gives Apple Watch to start trainings with (decision 0061): the templates and
/// the exercises they contain.
struct TrainingCatalog: Codable, Hashable {
    /// In the order the iPhone shows them.
    var templates: [StartableTemplate]
    var exercises: [ExerciseSummary]
}
