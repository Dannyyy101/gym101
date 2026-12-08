import Foundation
import OpenAPIRuntime
import OpenAPIURLSession

/// Creates the client for the gym101 API.
enum APIClientFactory {
    /// Every request carries an access token from `tokenProvider`.
    static func makeClient(tokenProvider: AccessTokenProvider) -> Client {
        Client(
            serverURL: baseURL(),
            configuration: Configuration(dateTranscoder: FlexibleISO8601DateTranscoder()),
            transport: URLSessionTransport(),
            middlewares: [AuthMiddleware(tokenProvider: tokenProvider)]
        )
    }

    /// Server address from the `API_BASE_URL` build setting.
    private static func baseURL() -> URL {
        guard let value = Bundle.main.object(forInfoDictionaryKey: "APIBaseURL") as? String,
              let url = URL(string: value) else {
            fatalError("The API_BASE_URL build setting is missing or invalid.")
        }
        return url
    }
}
