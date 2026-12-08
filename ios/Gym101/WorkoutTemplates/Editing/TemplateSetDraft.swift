import Foundation

/// A set in the template form. The id only identifies the row while editing.
struct TemplateSetDraft: Identifiable {
    let id = UUID()
    var value: TemplateSetValue
}
