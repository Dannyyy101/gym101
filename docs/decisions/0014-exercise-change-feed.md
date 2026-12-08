# 0014: Change feed for syncing exercises

- **Date:** 2026-12-08
- **Status:** Accepted, global lock, per-type feed, and soft deletes superseded by [0021](0021-sync-core-for-all-data-types.md)

## Context

The app stores exercises on the device and syncs them ([0001](0001-backend-and-sync.md)). It needs to fetch only what changed since its last sync, including deletions.

## Decision

- Every insert, update, and delete gives the exercise a new `version` from the database sequence `change_version_seq`.
- Deletes are soft deletes: `deleted_at` is set and the row stays. Normal reads (`GET /exercises`, `GET /exercises/{id}`) ignore deleted rows.
- `GET /exercises/changes?since=<version>&limit=<n>` returns `{ "items": [{ "exercise": {...}, "deleted_at": ... | null }], "next_since": <version>, "has_more": <bool> }`, ordered by `version`. It includes deleted exercises. `limit` defaults to 100 and is at most 500. The client stores `next_since` and sends it as `since` next time.
- Every write transaction takes the advisory lock `pg_advisory_xact_lock(7101001)` before taking a version number (`lock_version_order` in `backend/src/sync.rs`). This makes versions commit in the order they were taken. Without it, a transaction with a lower version could commit after a client already read a higher one, and the client would never see that change.

## Consequences

- Clients get every change exactly once, including deletes, with a single number as sync state.
- Writes are serialized across all synced tables. That is fine for the expected load and can be revisited with a different ordering scheme if writes become a bottleneck.
- Soft-deleted rows stay in the database. Removing them for good (once all clients have seen the delete) is not built yet.
