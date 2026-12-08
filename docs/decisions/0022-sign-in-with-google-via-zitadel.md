# 0022: Sign in with Google via Zitadel

- **Date:** 2026-12-08
- **Status:** Accepted

## Context

Syncing per user ([0021](0021-sync-core-for-all-data-types.md)) needs accounts. All apps of project101 already sign in through the shared Zitadel instance at `https://auth.project101.tech` (set up in the `infra` repository: chart `helm/auth`, app setup in `argocd/README.md`). Labs-101 also uses it, but its integration is not correct and is not a reference for gym101; `infra` is. Users should sign in with their Google account.

## Decision

- **Identity provider:** the shared Zitadel instance is the only issuer the backend trusts (`https://auth.project101.tech`). gym101 gets its own Zitadel project `gym101`.
- **Google through Zitadel:** Google is configured in Zitadel as an external identity provider, with automatic user creation and linking by verified email. The app never talks to Google directly. It asks Zitadel to go straight to Google (scope `urn:zitadel:iam:org:idp:id:<google idp id>`), so the user sees the Google sign-in, not the Zitadel login page.
- **The user's identity is the Zitadel user ID** (`sub`), never the Google account ID. A later second provider (e.g. Sign in with Apple) links to the same user.
- **iOS app:** Zitadel application of type Native, authorization code flow with PKCE, no client secret. The sign-in runs in `ASWebAuthenticationSession`. Access and refresh tokens are stored in the Keychain. Refreshes happen one at a time (Zitadel rotates refresh tokens), before a request when the access token is expired and once more after a `401`.
- **Access tokens are JWTs.** The backend checks them itself: signature against Zitadel's JWKS (cached, fetched again for an unknown key ID), issuer, audience (the `gym101` project ID), and expiry. There is no call to Zitadel per request.
- **Users table:** the backend creates a `users` row the first time a Zitadel user calls the API, keyed by `sub`. It stores no name or email.
- **Every endpoint except `/health` requires a valid token.** Missing or invalid tokens get `401` in the uniform error format ([0011](0011-uniform-error-format.md)).
- **Offline first stays:** using the app never needs a connection or a fresh token. Only syncing does. If the refresh token is no longer valid, local data and pending changes stay, and the app asks to sign in again to continue syncing.
- **One account per device database:** the local database belongs to the account that signed in (model `LocalAccount`). Signing out deletes the tokens and the local data; signing in with another account starts from an empty database. Data from before sign-in existed is taken over by the first account.
- **Who may sign in:** every Zitadel user, like hive (project without "Check authorization on Authentication"). With Google sign-up that is anyone with a Google account.
- **Google for the whole instance:** the Google provider is set up at the instance level of Zitadel (default settings), so the login pages of the other apps also show it. It grants no access by itself. Google shows the sign-in as "continue to project101.tech", the name of the Google OAuth client, not "Gym101".
- **Sign-in on first launch:** the app shows only a sign-in page until the first sign-in.
- **Sign in with Apple:** not needed for development and TestFlight, required before an App Store release.
- **Dependencies:** backend `jsonwebtoken` and `reqwest` (both with rustls and aws-lc). iOS none: the PKCE flow is written on top of SwiftUI's `WebAuthenticationSession` and `URLSession`.
- **Spec and Bruno:** the spec declares an HTTP bearer scheme (`bearerAuth`, JWT) for every endpoint except `/health`, and documents `401` on all of them. Bruno sends `{{token}}`, set in a global Bruno environment from a token of the Zitadel service user `gym101-dev` (`backend/README.md`). An OAuth2 client-credentials scheme would let Bruno fetch the token itself, but it would put the project id into the spec and describe a flow the app doesn't use.

The steps are in [docs/plans/auth.md](../plans/auth.md).

## Consequences

- The backend needs an HTTP client and a JWT library (new dependencies).
- Bruno requests need a token; a Zitadel machine user provides one for development.
- Without Sign in with Apple as an additional option, the app does not meet App Store Review Guideline 4.8 for third-party login. Adding it is a Zitadel setting plus a second button, without changes to the backend.
- Token lifetimes are Zitadel instance settings and apply to all project101 apps.
