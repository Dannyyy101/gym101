import SwiftData
import SwiftUI

/// Reports every start, change, and end of the running workout to `PhoneTrainingSync`, so Apple
/// Watch shows the same (decision 0061).
struct WatchTrainingReporter: ViewModifier {
    @Query private var activeWorkouts: [ActiveWorkoutRecord]
    @Environment(\.phoneTrainingSync) private var sync

    func body(content: Content) -> some View {
        content.onChange(of: activeWorkouts.first?.runningTraining) { old, new in
            report(old: old, new: new)
        }
    }

    private func report(old: RunningTraining?, new: RunningTraining?) {
        if let old, old.id != new?.id {
            sync?.trainingEnded(old)
        }
        if let new {
            sync?.trainingChanged(new)
        }
    }
}

extension View {
    /// Keeps Apple Watch up to date with the running workout (see `WatchTrainingReporter`).
    func reportsTrainingToWatch() -> some View {
        modifier(WatchTrainingReporter())
    }
}
