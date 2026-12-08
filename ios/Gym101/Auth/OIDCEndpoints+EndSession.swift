import Foundation

extension OIDCEndpoints {
    /// URL that ends the Zitadel session, so the next sign-in asks for an account again.
    func endSessionURL(idToken: String, clientID: String) -> URL {
        var components = URLComponents(url: endSessionEndpoint, resolvingAgainstBaseURL: false)!
        components.queryItems = [
            URLQueryItem(name: "id_token_hint", value: idToken),
            URLQueryItem(name: "client_id", value: clientID),
            URLQueryItem(name: "post_logout_redirect_uri", value: AuthConfiguration.postLogoutRedirectURI),
        ]
        return components.url!
    }
}
