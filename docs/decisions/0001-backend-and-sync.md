# 0001: Backend, database, API contract, and sync

- **Date:** 2026-12-08
- **Status:** Accepted, backend language and API contract superseded by [0002](0002-rust-backend.md), sync (one mechanism for workouts and Apple Health) superseded by [0021](0021-sync-core-for-all-data-types.md)

## Context

Strength training is the first feature to build. Exercises and workouts need a backend. The existing Labs-101 backend will not be used. Gyms often have poor reception, so logging must work offline. Apple Health data will be added later.

## Decision

- **Backend:** a new Swift server built with Vapor.
- **Database:** PostgreSQL.
- **API contract:** an OpenAPI spec is the single source of truth for all DTOs and endpoints. The Swift types for the app and the server are generated from it with `swift-openapi-generator`.
- **Compatibility:** forward and backward compatibility is enforced by rules plus a CI check (`oasdiff breaking`):
  - Only additive changes: new fields are optional or have a default. Never rename, remove, or change the type of a field, and never make an optional field required.
  - Clients ignore unknown fields.
  - Every enum has an unknown fallback case.
  - Unavoidable breaking changes go into a new endpoint version (`/v2/...`); the old one stays until no app version uses it. A minimum app version check can force very old apps to update.
  - Database changes follow expand/contract: add new, migrate data, remove old only when nothing reads it anymore.
- **Sync:** the app is offline-first, with local storage that syncs with the backend through one generic mechanism used for both workouts and Apple Health data:
  - IDs are UUIDs generated on the device. Apple Health records use their HealthKit sample UUID.
  - Every record has a server-assigned change version and is soft-deleted.
  - The app pushes local changes and pulls everything changed since its last sync.
  - Conflicts are resolved with last write wins per record.

## Consequences

- One language (Swift) for app and server.
- DTO mismatches between app and server fail at build time.
- Breaking API changes are caught in CI instead of in production.
- Sending Apple Health data to the server requires explicit user consent and a privacy policy, must never be used for advertising, and needs encryption and a way for users to delete their data.
