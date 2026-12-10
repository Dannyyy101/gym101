import Foundation

/// A set of the running workout: its values (prefilled, editable), the rest after it, and
/// whether it is checked off. Only checked-off sets are saved when the workout is finished.
struct ActiveSetValue: Codable, Hashable, Identifiable {
    /// Identifies the set while the workout runs.
    var id = UUID()
    var values: TemplateSetValue
    var isCompleted = false
}
