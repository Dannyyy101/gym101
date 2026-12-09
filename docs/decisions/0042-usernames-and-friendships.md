# 0042: Usernames and friendships

- **Date:** 2026-12-09
- **Status:** Accepted

## Context

Epic #13 (friends) needs users to find each other. Users only have a Zitadel user id; no name or email is stored ([0022](0022-sign-in-with-google-via-zitadel.md)).

## Decision

- **Users are found by a username.** `users.username` is unique, 3 to 20 characters of lowercase letters, digits and underscores. No email or real name is stored or exposed.
- **Set once.** `PUT /me/username` sets it; a second call fails with `403`, a taken name with `409`. `GET /me` returns `username` (`null` until set), so the app knows whether to show the welcome screen. The welcome screen suggests a name from Zitadel and lets the user choose their own (iOS, not part of #14). Changing the username later is not supported yet (tracked as a GitHub issue).
- **Search by prefix.** `GET /users?query=` matches the start of the username, needs at least 2 characters and excludes the signed-in user. Only users with a username can be found.
- **One row per pair.** `friendships` holds a request (`pending`) that becomes a friendship (`accepted`). A unique index on the unordered pair allows at most one row per two users, so a request in the opposite direction while one is pending fails with `409`.
- **Endpoints.** `POST /friend-requests`, `GET /friend-requests/incoming`, `GET /friend-requests/outgoing`, `POST /friend-requests/{id}/accept` (receiver only), `DELETE /friend-requests/{id}` (receiver declines, sender cancels), `GET /friends`, `DELETE /friends/{user_id}`. Both users need a username to send a request.
- **Plain endpoints, no sync.** Friendships involve two users, which the per-user and shared scopes of the sync core ([0021](0021-sync-core-for-all-data-types.md)) don't cover. The lists are paginated endpoints; the app loads them online.

## Consequences

- Users who never pick a username can't send or receive requests.
- A declined or cancelled request is deleted, so either user can send a new one.
- Offline use of the friends list and push notifications for requests need new work later.
