# 0016: iOS offline-first storage and sync

- **Date:** 2026-12-08
- **Status:** Accepted, push per record and sync code per type superseded by [0021](0021-sync-core-for-all-data-types.md)

## Context

The app must work without a connection in the gym ([0001](0001-backend-and-sync.md)). Its types must come from the backend's OpenAPI spec ([0002](0002-rust-backend.md)).

## Decision

- **Generated client:** `ios/Gym101/openapi.json` is a symlink to `backend/openapi.json`. The `swift-openapi-generator` build plugin generates the types and the client at build time (`openapi-generator-config.yaml`). There is no hand-written DTO.
- **Server URL:** the build setting `API_BASE_URL` (default `http://localhost:8080`) is written to `Info.plist` as `APIBaseURL` and read by `APIClientFactory`. `NSAllowsLocalNetworking` allows plain HTTP to local addresses.
- **Local storage:** SwiftData. `ExerciseRecord` and `CategoryRecord` hold the data; `SyncState` holds the change feed position per feed. Enum fields are stored as raw API strings ([0015](0015-open-enums-in-the-spec.md)).
- **Local changes:** the UI only writes locally. A changed record is marked with `pendingChangeValue` (`create`, `update`, `delete`). Deleted records stay hidden locally until the server confirms the delete.
- **Sync:** `SyncWorker` (a SwiftData `ModelActor`) first pushes pending changes, then reloads categories (full replace), then pulls the exercise change feed ([0014](0014-exercise-change-feed.md)). `SyncCoordinator` runs one sync at a time. It syncs when the app becomes active and on pull-to-refresh.
- **Conflicts:** last write wins on the server. On pull, a record with a pending local change is not overwritten.
- **Push errors:** `409` on create becomes an update, `404` on update or delete removes the record locally, `422` leaves the change pending.

## Consequences

- The app works fully offline. Changes reach the server on the next sync.
- Building from the command line needs `-skipPackagePluginValidation -skipMacroValidation`. Xcode asks once to trust the OpenAPI generator plugin.
- A change rejected with `422` stays pending and is retried on every sync. There is no UI for it yet.
- Categories are reloaded completely on every sync. That is fine while there are only a few.
