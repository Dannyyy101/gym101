# Plan: Sign in with Google via Zitadel

Implements [0022](../decisions/0022-sign-in-with-google-via-zitadel.md). Comes before the sync core ([sync-core.md](sync-core.md)), which needs users.

Reference for the Zitadel setup is the `infra` repository (chart `helm/auth`, sections "Zitadel: Login für …" in `argocd/README.md`), not Labs-101.

## Status

- Phase 1 (Google and Zitadel): done by hand, steps in `infra/argocd/README.md`. The Google provider sits at the instance level. Checked: the app's client id and redirect URI are accepted, the sign-in goes straight to Google, the service user's token carries the project as audience.
- Phase 2 (backend): done. Tested against a local fake issuer (missing, wrong-audience, expired, wrongly signed tokens, unknown key id, Zitadel unreachable) and, from the Docker image, against the real Zitadel's keys.
- Phase 3 (iOS): done except the "Sign Out" button, whose place isn't decided yet (`AuthSession.signOut` exists). Tested in the simulator against a fake issuer: sign-in, sync with token, token refresh with rotation, rejected refresh token → "Sign In Again".
- Phase 4 (docs): done (`ios/README.md`, `backend/README.md`, `infra/argocd/README.md`).
- Configuration values are filled in (`backend/compose.yaml`, iOS build settings). The local backend accepts the service user's token.

## Open questions

Answered 2026-12-08: all recommendations accepted (recorded in 0022).

1. **Google on the login page of the other apps.** An external identity provider is activated in the login policy of an organization (or the instance). Every app of that organization (labs-101, hive, rezepte, Argo CD, Grafana) then also shows "Sign in with Google". *Recommendation:* accept it; it does not grant access anywhere by itself (Argo CD and Grafana still check roles). Alternative: a separate Zitadel organization `gym101` with its own login policy, selected with the scope `urn:zitadel:iam:org:id:<org id>`.
2. **Who may use gym101?** *Recommendation:* every Zitadel user, like hive (project without "Check authorization on Authentication"). With Google sign-up this means anyone with a Google account.
3. **Sign-in required on first launch?** *Recommendation:* yes. The app shows a sign-in page until the first sign-in; afterwards it never needs a connection again. Alternative: use the app without an account and sign in later to sync; that needs a step that hands local data over to the new account.
4. **Sign in with Apple.** App Store Review Guideline 4.8 requires it (or an equivalent privacy-friendly login) when Google login is offered. *Recommendation:* fine to skip for development and TestFlight, required before an App Store release. Same mechanism, second identity provider in Zitadel.
5. **New dependencies.** Backend: `jsonwebtoken` (JWT checks) and `reqwest` with rustls (fetching JWKS). iOS: none, the PKCE flow is written by hand on top of `ASWebAuthenticationSession` and `URLSession` (about four HTTP calls). Alternative for iOS: AppAuth-iOS.

## Phase 1: Google and Zitadel (by hand, documented in `infra`)

Add a section "Zitadel: Login für gym101" to `infra/argocd/README.md` with these steps.

1. **Google Cloud Console**
   - OAuth consent screen: type External, app name "Gym101", scopes `openid`, `email`, `profile`. Set the publishing status to "In production"; in "Testing" only listed test users can sign in and refresh tokens expire after 7 days.
   - Credentials → OAuth client ID of type "Web application". Authorized redirect URI: the callback URL that Zitadel shows when creating the Google provider (step 2). Keep client ID and secret.
2. **Zitadel: Google provider** (in the organization from open question 1)
   - Identity Providers → Google, with the client ID and secret from step 1, scopes `openid profile email`.
   - Options: automatic creation on, account creation allowed, account linking allowed, automatic linking by verified email. Existing Zitadel users with the same Gmail address keep their user ID.
   - Login policy: allow external identity providers, activate Google.
   - Note the provider's ID (needed for the scope `urn:zitadel:iam:org:idp:id:<id>`).
3. **Zitadel: project** `gym101`, without "Check authorization on Authentication" (open question 2). Note the project ID; it is the audience the backend checks.
4. **Zitadel: application** "Gym101 iOS" in the project
   - Type Native, authentication method PKCE.
   - Redirect URI `com.gym101.gym101:/auth/callback`, post logout URI `com.gym101.gym101:/auth/signed-out`.
   - Token settings: auth token type JWT, refresh token on.
   - Note the client ID. There is no secret.
5. **Zitadel: machine user** `gym101-dev` for Bruno and local testing
   - Generate a client secret (client credentials).
   - Access token type JWT.
   - It gets a token with `grant_type=client_credentials` and `scope=openid urn:zitadel:iam:org:project:id:<project id>:aud`. In gym101 it is a separate user with its own data.

**Done when:** a token from the machine user decodes with `iss = https://auth.project101.tech` and the project ID in `aud`, and a browser sign-in through the authorize URL with the Google scope lands directly on Google.

## Phase 2: Backend

1. **Configuration** (`src/config.rs`, `compose.yaml`): `AUTH_ISSUER` (`https://auth.project101.tech`) and `AUTH_AUDIENCE` (project ID). The local backend checks tokens of the real Zitadel; there is no local Zitadel.
2. **Migration** `users`: `id UUID PRIMARY KEY DEFAULT gen_random_uuid()`, `zitadel_user_id TEXT NOT NULL UNIQUE`, `created_at`, `updated_at` with the `set_updated_at` trigger.
3. **Module `src/auth/`**, one responsibility per file:
   - `jwks.rs`: reads `jwks_uri` from `<issuer>/.well-known/openid-configuration`, caches the keys, fetches them again for an unknown `kid` (at most once per minute).
   - `verifier.rs`: checks a bearer token: RS256 only, signature, `iss`, `aud` contains the project ID, `exp`/`nbf` with 60 s leeway. Returns `sub`.
   - `users.rs`: `ensure_user(pool, sub) -> user_id` in one query (`INSERT … ON CONFLICT (zitadel_user_id) DO UPDATE … RETURNING id`).
   - `extractor.rs`: `AuthUser { user_id }` as an Axum `FromRequestParts` extractor using the verifier and `ensure_user`.
4. **App state:** the router state changes from `PgPool` to an `AppState { pool, verifier }` with `FromRef` for both, so existing handlers keep extracting `State<PgPool>`.
5. **Errors:** `ApiError::Unauthorized` → `401`, uniform error body, header `WWW-Authenticate: Bearer`.
6. **Endpoints:** every handler except `health` takes `AuthUser`. Scoping the data by `user_id` happens in the sync core plan (phase 1); until then the extractor only enforces a valid token.
7. **OpenAPI:** security scheme `bearerAuth` (HTTP bearer, format JWT) as the global requirement, `/health` without. Regenerate `openapi.json` and the Bruno collection (CLAUDE.md rule 6). Check what `bru import` makes of the security scheme. The requests must get their token from a collection variable without hand edits; if the import can't do that, stop and decide together.
8. **Bruno token:** document in `backend/README` (or the Bruno collection's docs if generated) how to get the machine user's token into the variable.

**Done when:** requests without a token get `401`, requests with the machine user's token work, and a `users` row exists for it.

## Phase 3: iOS

1. **Build settings → Info.plist** (like `API_BASE_URL`): `AUTH_ISSUER`, `AUTH_CLIENT_ID`, `AUTH_PROJECT_ID`, `AUTH_GOOGLE_IDP_ID`.
2. **Folder `Gym101/Auth/`**, one responsibility per type:
   - `OIDCConfiguration`: loads and caches the discovery document (authorize, token, revoke, end session endpoints).
   - `PKCE`: code verifier and S256 challenge.
   - `AuthorizationRequest`: builds the authorize URL with `state`, `nonce`, the PKCE challenge and the scopes `openid offline_access urn:zitadel:iam:org:project:id:<project id>:aud urn:zitadel:iam:org:idp:id:<google idp id>`.
   - `WebSignIn`: runs `ASWebAuthenticationSession` with the callback scheme `com.gym101.gym101` and returns the code. Not ephemeral, so an existing Google session is reused.
   - `TokenClient`: code exchange, refresh, revoke, via `URLSession` (Zitadel is not part of the gym101 spec).
   - `TokenStore`: Keychain storage of access token, refresh token, expiry and `sub` (`kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly`).
   - `AuthSession` (`@Observable`, main actor): state `signedOut`, `signedIn(sub)`, `needsSignIn(sub)` (refresh token no longer valid). Methods `signIn()`, `signOut()`.
   - `AccessTokenProvider` (actor): returns a valid access token and runs at most one refresh at a time. Network errors keep the tokens; `invalid_grant` switches the session to `needsSignIn`.
   - `AuthMiddleware`: `ClientMiddleware` of swift-openapi-runtime. Adds `Authorization: Bearer …`; on `401` refreshes once and repeats the request.
3. **Client:** `APIClientFactory` adds the middleware.
4. **Sign-in page** (`SignInPage`): shown while `signedOut`. App name, short text, "Sign in with Google" button following Google's branding rules and the app's visual style. After sign-in the tabs appear.
5. **Account binding:** `SyncState` stores the `sub` the local data belongs to. When a different `sub` signs in, the local database is emptied before the first sync.
6. **Sync:** `SyncCoordinator` only syncs while `signedIn`. In `needsSignIn` the exercise list shows a hint row "Sign in again to sync" (Apple pattern: like iCloud's "Sign in to iCloud" banner in Settings).
7. **Sign out:** a "Sign Out" row (destructive, confirmation action sheet like Settings → Apple Account; it says how many changes are not synced yet). It revokes the refresh token, ends the Zitadel session through the end session endpoint, deletes the Keychain items, and empties the local database. Where the row lives depends on where account settings go (not designed yet).

**Done when:** a fresh install shows the sign-in page, Google sign-in leads into the app, the app syncs with the token, the app works offline after sign-in, killing the app keeps the session, and signing out empties the app.

## Phase 4: Documentation

- `ios/README.md`: the new build settings and their development values.
- `backend/README` or `compose.yaml` comments: `AUTH_ISSUER`, `AUTH_AUDIENCE`, getting a dev token.
- `infra/argocd/README.md`: section from phase 1 (separate commit in the `infra` repository).

## Not part of this plan

- Deploying the gym101 backend to the cluster (no chart in `infra` yet).
- Sign in with Apple (open question 4).
- Account deletion. Required by App Store Guideline 5.1.1(v) before release; it deletes the user's rows and the Zitadel user.
