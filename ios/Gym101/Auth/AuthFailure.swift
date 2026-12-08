import OpenAPIRuntime

/// Why the app could not get an access token for a request.
enum AuthFailure: Error {
    /// Nobody is signed in.
    case signedOut
    /// Zitadel rejected the refresh token; the user has to sign in again to sync.
    case signInRequired

    /// Whether `error`, possibly wrapped by the API client, means the user has to sign in again.
    static func requiresSignIn(_ error: Error) -> Bool {
        let underlying = (error as? ClientError)?.underlyingError ?? error
        return (underlying as? AuthFailure) == .signInRequired
    }
}
