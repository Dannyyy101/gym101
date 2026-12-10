import Foundation
import OSLog

/// Keeps the running training on the watch, so it survives the app being closed (decision 0061).
struct TrainingFile {
    private let url = URL.applicationSupportDirectory.appending(path: "running-training.json")
    private let logger = Logger(subsystem: "com.gym101.Gym101.watchkitapp", category: "Training")

    /// `nil` if no training runs.
    func load() -> TrainingState? {
        guard let data = try? Data(contentsOf: url) else { return nil }
        return try? JSONDecoder().decode(TrainingState.self, from: data)
    }

    /// Saves the training, or removes it for `nil`.
    func save(_ state: TrainingState?) {
        do {
            guard let state else {
                try? FileManager.default.removeItem(at: url)
                return
            }
            try FileManager.default.createDirectory(at: .applicationSupportDirectory, withIntermediateDirectories: true)
            try JSONEncoder().encode(state).write(to: url, options: .atomic)
        } catch {
            logger.error("Saving the training failed: \(error.localizedDescription)")
        }
    }
}
