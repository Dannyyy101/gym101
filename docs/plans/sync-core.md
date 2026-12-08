# Plan: Sync core for all data types

Implements [0021](../decisions/0021-sync-core-for-all-data-types.md). Needs [auth.md](auth.md) phases 1 and 2 first (users and the `AuthUser` extractor).

## Status

- Phases 1–3 (backend): done. Migrations 0006–0008 applied locally; the existing exercises belong to the owner's account (`scripts/assign-unowned-exercises.sql`). Tested with a throwaway user: isolation between users, REST writes in the feed in version order, tombstones, a mixed push, `422` above 500 changes.
- Phase 4 (iOS): done. Tested in a second simulator against a test database and a fake issuer:
  - First sync after sign-in: no push (nothing pending), feed from `0`, categories.
  - 30 creates, 5 edits, 3 deletes made offline, plus 2 changes on the server meanwhile: one push request (38 changes) and one feed request; afterwards server and app have the same 38 exercises (id, name, version) and nothing is pending.
  - An edit made while its push was held back by a proxy stays pending and goes out with the next sync.
  - An edit of an exercise that was deleted on the server meanwhile: result `deleted`, the app drops it.
- The optional record fields of the sync types were missing in the generated Swift code; fixed by [0023](../decisions/0023-optional-object-fields-in-the-spec.md).
- Phase 5 (docs): the READMEs don't list endpoints, nothing to change.
- Afterwards exercises became shared ([0024](../decisions/0024-shared-exercises.md)): records belong to a scope, the feed position is an opaque cursor with one position per scope, and only the creator may delete an exercise (push result `forbidden`). Tested with two users and in the simulator.

## Open questions

Answered 2026-12-08: all recommendations accepted (recorded in 0021).

1. **Shared exercise library?** Should there be built-in exercises that every user sees (with `creator_id = null`), or does every user only have their own? *Recommendation:* only their own for now. A shared library later becomes reference data with its own feed, like categories, and can be added without changing the user sync.
2. **Existing exercises on the server.** *Recommendation:* assign them to your account during the migration. Alternative: delete them.
3. **Old endpoints.** *Recommendation:* remove `GET /exercises/changes` (no released app uses it), keep the per-record exercise endpoints for Bruno and tools.

## Phase 1: Ownership (backend)

1. **Migration (expand):** `exercises.user_id UUID REFERENCES users (id)`, nullable for now.
2. **Backfill:** a one-off SQL file run by hand that sets `user_id` (and `creator_id`) of all existing exercises to your `users.id` (open question 2). Then a migration (contract) makes `user_id` `NOT NULL` and adds the index `(user_id, name, id)` for the list.
3. **Repository:** every exercise query gets `user_id` from `AuthUser` and filters by it. Other users' records answer `404`. `creator_id` of new exercises is the user.
4. **ID taken by another user:** IDs are global primary keys. A create with an ID that belongs to another user answers `409` and does not touch the other record.
5. **Per-user lock:** replace `lock_version_order` with `lock_user_changes(conn, user_id)` → `pg_advisory_xact_lock(hashtextextended(user_id::text, 7101001))`. Hash collisions only make two users wait for each other.

**Done when:** two machine users (or the machine user and you) each only see their own exercises.

## Phase 2: Change log and one feed (backend)

1. **Migration:** table `sync_changes (user_id UUID NOT NULL REFERENCES users, entity_type TEXT NOT NULL, entity_id UUID NOT NULL, version BIGINT NOT NULL, deleted BOOLEAN NOT NULL, PRIMARY KEY (entity_type, entity_id))`, index `(user_id, version)`. Backfill from `exercises`, including rows with `deleted_at` as tombstones.
2. **`record_change(tx, user_id, entity_type, entity_id, deleted) -> version`** in `src/sync/`: takes the per-user lock, takes the next version, upserts the `sync_changes` row, returns the version. The record row gets the same version.
3. **Exercises use it:** create, update, and delete call `record_change`. Delete removes the exercise and its body parts. Normal reads no longer need `deleted_at IS NULL`.
4. **Feed loaders:** trait `FeedLoader { entity_type(); load(user_id, ids) -> items }`, one implementation per type (`ExerciseFeedLoader`), registered in one list.
5. **`GET /sync/changes?since=&limit=`:** reads `sync_changes` for the user with `version > since` ordered by version (limit + 1 for `has_more`), groups the IDs by type, loads each type with one query, and returns items `{ entity_type, id, version, deleted, exercise? }` with `next_since` and `has_more`. `entity_type` is an open string ([0015](../decisions/0015-open-enums-in-the-spec.md)). Items of a type without a loader are left out but still advance `next_since`.
6. **Remove** `GET /exercises/changes` (open question 3).
7. **Contract migration:** drop `exercises.deleted_at` once nothing reads it.
8. Regenerate `openapi.json` and the Bruno collection.

**Done when:** creating, editing, and deleting exercises (REST endpoints) shows up in `/sync/changes` in version order, deletes as `deleted: true` without a record.

## Phase 3: Batch push (backend)

1. **Push handlers:** trait `PushHandler { entity_type(); upsert(tx, user_id, id, payload); delete(tx, user_id, id) }`, one implementation per type (`ExercisePushHandler`, reusing the exercise validation), registered in one list.
2. **`POST /sync/push`:** body `{ changes: [{ entity_type, id, operation: "upsert" | "delete", exercise? }] }`, at most 500 changes (`422` above). One transaction, the per-user lock taken once, a savepoint per change.
3. **Results:** `{ results: [{ entity_type, id, result, record?, error? }] }` in request order:
   - `applied`, with the server fields (`version`, `created_at`, `updated_at`, `creator_id`).
   - `invalid`, with the error body from [0011](../decisions/0011-uniform-error-format.md); the change is rolled back to its savepoint.
   - `deleted`: the record has a tombstone, it is not brought back. Also the result for deleting something that never existed.
   - `unknown_type`: no handler for `entity_type`.
4. Regenerate `openapi.json` and the Bruno collection, with an example body that works as is.

**Done when:** one request with a valid upsert, an invalid upsert, and a delete returns three matching results, and only the valid ones are stored.

## Phase 4: Generic sync engine (iOS)

1. **Protocol `SyncedRecord`** (SwiftData model types): `entityType`, `id`, `pendingChange`, `localRevision`, a function that builds its push change, and a static function that applies a feed item. `ExerciseRecord` conforms in `ExerciseRecord+Sync.swift`. A registry lists the record types.
2. **`localRevision: Int`** (default `0`) on `ExerciseRecord`. `ExerciseStore` increases it with every create, update, and delete.
3. **Push** (`SyncPush.swift`): collects pending records of all registered types, sends them in batches of 200, and remembers the revision of each. Per result:
   - `applied`: take over the server fields; clear the pending mark only if `localRevision` is unchanged.
   - `deleted`: delete the record locally.
   - `invalid`, `unknown_type`: leave pending.
4. **Pull** (`SyncPull.swift`): one `SyncState` with feed name `all`. Applies items through the registry and skips items of unknown types and records with a pending change (local change wins, as before).
5. **Feed restart on new types:** `SyncState` stores the list of entity types the app knew at the last pull. If the app knows more types now, `since` starts again at `0`.
6. **Order of a sync:** push → feed → categories (categories unchanged).
7. **Remove** `ExercisePush.swift`, `ExercisePull.swift`, and the old `exercises` sync state.
8. **Local data:** no released app, so the app may start the new feed from `0`. Pending local changes are pushed first, so nothing is lost.

**Done when:** offline: create 30 exercises, edit 5, delete 3; online: one push request and one feed request bring server and app in line. Editing an exercise while its push is running keeps the edit pending.

## Phase 5: Documentation

- Status lines of 0001, 0014, and 0016 point to 0021 (done together with the decision).
- `ios/README.md` and backend docs: the new endpoints, if they describe endpoints.

## Adding a data type afterwards (e.g. workouts)

Backend: migration with `user_id` and `version`, model, validation, a `FeedLoader`, a `PushHandler`, an optional field in the feed item and push change, both registered. iOS: a SwiftData model with `pendingChangeValue` and `localRevision`, a `SyncedRecord` conformance, registered. No change to the sync code itself.

## Not part of this plan

- **Apple Health:** own upload-only pipeline, own decision when it is built (see 0021).
- **When syncs run** (timer, background refresh, silent push): separate topic.
- **Cleaning up tombstones** in `sync_changes`.
- **UI for changes the server rejected** (`invalid`).
