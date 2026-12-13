# 0021: Sync core for all data types

- **Date:** 2026-12-08
- **Status:** Accepted, partly replaced by [0024](0024-shared-exercises.md) (shared exercises, scopes, feed cursor) and [0082](0082-post-runs-rides-and-swims-to-the-feed.md) (runs, rides and swims from Apple Health are uploaded as workouts)
- **Replaces parts of:** [0001](0001-backend-and-sync.md) (one mechanism for workouts and Apple Health), [0014](0014-exercise-change-feed.md) (global lock, per-type feed, soft deletes in the record table), [0016](0016-ios-offline-first-sync.md) (one request per pushed record, sync code per type)

## Context

The sync built in 0014 and 0016 works for exercises, but it does not scale to workouts, templates, runs, nutrition, and Apple Health:

- Every pending record is pushed with its own request. A workout logged offline with 25 sets needs 25+ requests; a Health history needs hundreds of thousands.
- Every data type needs its own change feed endpoint and its own push, pull, and mapping code. Every sync makes one feed request per type.
- One global advisory lock serializes the writes of all users.
- There are no users: the feed returns every exercise in the database.
- An edit made while the push of the same record is running can be lost, because the push clears the pending mark afterwards.
- Apple Health data has a different source of truth (HealthKit on the device) and only needs to go up, not down.

## Decision

- **Everything belongs to a user.** Every synced record has a `user_id`. All reads, writes, and feeds are scoped to the signed-in user (authentication: [0022](0022-sign-in-with-google-via-zitadel.md)). Records of other users answer `404`.
- **Per-user ordering.** Versions still come from the global sequence `change_version_seq`, but the advisory lock is taken per user (key derived from `user_id`), so users no longer wait for each other. Ordering only has to hold within one user's feed.
- **Change log instead of soft deletes.** Every write records `(user_id, entity_type, entity_id, version, deleted)` in one table `sync_changes`, in the same transaction. Deleting a record removes its row; the tombstone lives in `sync_changes`. Tombstones can later be cleaned up in one place.
- **One feed for all types.** `GET /sync/changes?since=&limit=` reads `sync_changes` and returns typed items: `entity_type` (open string, [0015](0015-open-enums-in-the-spec.md)), `id`, `version`, `deleted`, and one optional field per type with the record (e.g. `exercise`). A new type adds a new optional field. The client stores one `since` for the whole feed.
- **Batch push.** `POST /sync/push` takes up to 500 changes of any type. Each change is an idempotent `upsert` or `delete`. The server applies them in one transaction with a savepoint per change and returns one result per change (`applied`, `invalid`, `deleted`, `unknown_type`). Upsert replaces the create/`409`/update sequence. A record that was deleted on the server is not brought back; the result `deleted` tells the client to drop it.
- **Extendable on both sides.** A data type plugs into the sync by adding code, not by changing the sync: on the server one feed loader and one push handler per type, on iOS one conformance to a sync protocol per record type, each registered in one list.
- **No lost edits.** Every local record has a `localRevision` counter that grows with every local edit. After a successful push, the pending mark is only cleared if the revision is still the one that was sent.
- **Unknown types.** The client skips feed items of types it does not know yet. When an app update adds a type, the app reads the feed again from `0`, so items skipped before arrive.
- **Only own exercises for now.** Every user has only the exercises they created; there is no shared library yet. A shared library would later be reference data with its own feed. The exercises that exist on the server today are assigned to the owner's account during the migration.
- **Reference data stays separate.** Categories (and any later shared data) are not part of the user feed. They keep their full reload while they are small.
- **Apple Health is not part of this sync.** It gets its own upload-only pipeline (batch upload driven by `HKAnchoredObjectQuery` anchors, no download, no copy in SwiftData), decided in its own record when it is built. It reuses the building blocks: HealthKit sample UUIDs, batch endpoints, per-user scoping.

The steps are in [docs/plans/sync-core.md](../plans/sync-core.md).

## Consequences

- A sync makes three requests (push, feed, categories) no matter how many data types exist, plus one more per 500 changes.
- Writes of one user are still serialized. That is fine for one person's devices.
- The endpoints `GET /exercises/changes` and the soft-delete column `exercises.deleted_at` go away. No app version using them has been released.
- The per-record REST endpoints for exercises stay for Bruno and tools, scoped to the user and writing to `sync_changes` as well.
- Requires authentication ([0022](0022-sign-in-with-google-via-zitadel.md)) to be built first.
