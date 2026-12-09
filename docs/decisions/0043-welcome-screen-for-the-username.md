# 0043: Welcome screen for the username

- **Date:** 2026-12-09
- **Status:** Accepted

## Context

Users find each other by a username that is set once ([0042](0042-usernames-and-friendships.md)). `GET /me` returns `username`, `null` until it is set. The app has to ask for it after sign-in, and it must stay usable offline ([0021](0021-sync-core-for-all-data-types.md)).

## Decision

- **Where the state lives:** `LocalAccount.usernameState` is `unknown`, `missing` or `set`. Each sync asks `GET /me` until the state is `set`. An offline user with state `unknown` is never blocked.
- **When it shows:** `ContentView` shows `WelcomePage` while the signed-in account's state is `missing`. It disappears once the state is `set`.
- **Prefill:** the app requests the `profile` scope and suggests the part of the ID token's `preferred_username` before an `@`, lowercased and stripped to the characters the API allows (`UsernameRules.sanitized`). The input is sanitised while typing. The user can change the suggestion.
- **Saving:** `PUT /me/username`. `409` shows "taken", `422` "not allowed", any other failure a connection message. `403` (already set, e.g. on another device) triggers a sync, which stores the state `set`.

## Consequences

- Zitadel must put `preferred_username` into the ID token ("User info inside ID token" on the application). Without it the field starts empty. Users who signed in before this change have no such claim in their stored token.
- A new required step for new users: friends can't be used without a username, and there is no skip.
- Changing the username later needs separate work (issue #59).
