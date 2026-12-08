import Foundation
import HTTPTypes
import OpenAPIRuntime

/// Adds the access token to every API request. If the server answers `401`, refreshes the
/// token once and sends the request again.
struct AuthMiddleware: ClientMiddleware {
    let tokenProvider: AccessTokenProvider

    func intercept(
        _ request: HTTPRequest,
        body: HTTPBody?,
        baseURL: URL,
        operationID: String,
        next: @Sendable (HTTPRequest, HTTPBody?, URL) async throws -> (HTTPResponse, HTTPBody?)
    ) async throws -> (HTTPResponse, HTTPBody?) {
        let token = try await tokenProvider.validAccessToken()
        let (response, responseBody) = try await next(authorized(request, with: token), body, baseURL)
        guard response.status == .unauthorized, canResend(body) else {
            return (response, responseBody)
        }
        let newToken = try await tokenProvider.accessToken(replacing: token)
        return try await next(authorized(request, with: newToken), body, baseURL)
    }

    private func authorized(_ request: HTTPRequest, with token: String) -> HTTPRequest {
        var request = request
        request.headerFields[.authorization] = "Bearer \(token)"
        return request
    }

    /// A body can only be sent twice if it can be read more than once.
    private func canResend(_ body: HTTPBody?) -> Bool {
        body.map { $0.iterationBehavior == .multiple } ?? true
    }
}
