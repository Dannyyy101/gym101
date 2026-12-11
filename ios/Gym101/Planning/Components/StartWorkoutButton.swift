import SwiftData
import SwiftUI

/// "Start Workout": runs `start`, with or without Apple Watch if one is paired (decision 0062).
/// Disabled while a workout is running (decision 0066).
struct StartWorkoutButton: View {
    let start: () throws -> Void
    @Query private var activeWorkouts: [ActiveWorkoutRecord]
    @State private var isChoosingDevice = false
    private let watchApp = WatchAppLauncher()

    var body: some View {
        Button("Start Workout", action: requestStart)
            .buttonStyle(PrimaryButtonStyle())
            .disabled(!activeWorkouts.isEmpty)
            .confirmationDialog("Start Workout", isPresented: $isChoosingDevice) {
                Button("Start with Apple Watch", action: startWithWatch)
                Button("Start Without Apple Watch", action: startOnPhone)
            }
    }

    /// Asks whether to use Apple Watch if one with the watch app is paired, otherwise starts.
    private func requestStart() {
        if watchApp.isAvailable {
            isChoosingDevice = true
        } else {
            startOnPhone()
        }
    }

    private func startWithWatch() {
        startOnPhone()
        watchApp.launch()
    }

    private func startOnPhone() {
        do {
            try start()
        } catch {
            assertionFailure("Starting the workout failed: \(error)")
        }
    }
}
