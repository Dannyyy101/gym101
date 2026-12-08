# 0024: Shared exercises

- **Date:** 2026-12-08
- **Status:** Accepted
- **Replaces parts of:** [0021](0021-sync-core-for-all-data-types.md) ("Only own exercises for now", the per-user feed position and lock)

## Context

[0021](0021-sync-core-for-all-data-types.md) gave every user only their own exercises. Exercises should instead be one library that every user sees and can change. The sync feed and its ordering were built per user: a change made by one user never reached another user's feed.

## Decision

- **Exercises are shared.** Every signed-in user can read, create, and edit every exercise. The last write wins; there is no merging of edits by different users.
- **Only the creator deletes.** `creator_id` stays the user who created the exercise. Deleting an exercise someone else created is refused (`403` on the REST endpoint, result `forbidden` in a push).
- **Every signed-in user edits.** Anyone who can sign in (decision [0022](0022-sign-in-with-google-via-zitadel.md): anyone with a Google account) can change the shared exercises. This is accepted while the app has few, known users. Editing can later be limited with a Zitadel role, without changing the sync.
- **Scopes.** Every synced record belongs to a scope: `shared` or the scope of one user (`user:<user id>`). Each entity type has one scope (exercises: `shared`). `sync_changes` stores the scope instead of the user; `exercises.user_id` goes away.
- **One lock per scope.** A write takes the advisory lock of each scope it writes, always in the same order. Shared writes of all users are serialized; writes of user records still only wait for the same user. A push takes only the locks of the types it contains.
- **One feed, one position per scope.** `GET /sync/changes` returns the changes of the user's scope and of `shared`, in version order. Versions are only ordered within a scope, so the read position is kept per scope. The API exchanges it as an opaque `cursor` string (`next_cursor` in the response); leaving it out reads from the start.
- **New push result `forbidden`.** The change is not allowed (e.g. deleting another user's exercise). Nothing is stored; the result carries the server's current record and an error. The client replaces its record with the server's and drops its pending change, so the exercise comes back.

## Consequences

- A sync still makes one push, one feed, and one categories request.
- Users see each other's exercises right away, including the existing ones and those of the `gym101-dev` service user.
- The feed API changes from `since`/`next_since` to `cursor`/`next_cursor`. No released app uses it.
- A later scope (e.g. a team) is one more scope kind; the feed, cursor, and locks handle it without other changes.
- The app only offers "Delete" for exercises the user created ([0025](0025-app-only-offers-allowed-deletes.md)).
