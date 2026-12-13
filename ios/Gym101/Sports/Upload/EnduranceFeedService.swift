/// Posts runs, rides and swims to the Feed and removes them, through the workout endpoints of
/// the API (decision 0082).
struct EnduranceFeedService {
    let client: Client

    /// Stores the workout on the server. A workout that is already there counts as posted:
    /// workouts in Apple Health don't change.
    func post(_ workout: EnduranceWorkout) async throws {
        switch try await client.createWorkout(body: .json(EnduranceWorkoutMapping.newWorkout(from: workout))) {
        case .created, .conflict: return
        default: throw EnduranceFeedServiceError.unexpectedResponse
        }
    }

    /// Deletes the workout on the server. One that is already gone counts as removed.
    func remove(workoutID: String) async throws {
        switch try await client.deleteWorkout(path: .init(id: workoutID)) {
        case .noContent, .notFound: return
        default: throw EnduranceFeedServiceError.unexpectedResponse
        }
    }
}

enum EnduranceFeedServiceError: Error {
    case unexpectedResponse
}
