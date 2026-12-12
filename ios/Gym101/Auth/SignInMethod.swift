/// How the user signs in at Zitadel.
enum SignInMethod {
    /// Zitadel goes straight to Google (decision 0022).
    case google
    /// Zitadel shows its own login page, for email and password (decision 0071).
    case email
}
