import Observation

/// The templates and exercises the iPhone sent last (decision 0061). Watch Connectivity keeps
/// them across launches, so the watch can start a training while the iPhone is away.
@MainActor
@Observable
final class CatalogStore {
    /// `nil` until the iPhone has sent one.
    var catalog: TrainingCatalog?
}
