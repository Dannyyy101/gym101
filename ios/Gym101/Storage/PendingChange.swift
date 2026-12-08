/// A local change of a record that still has to be sent to the server.
enum PendingChange: String {
    case create
    case update
    case delete
}
