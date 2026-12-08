# 0008: created_at and updated_at on every record

- **Date:** 2026-12-08
- **Status:** Accepted

## Context

Every record should show when it was created and last changed.

## Decision

- Every table that holds records (currently `categories` and `exercises`) has `created_at` and `updated_at` (`TIMESTAMPTZ`, not null).
- Both are set by the database, never by the client: `created_at` defaults to `now()`; `updated_at` is set by the shared trigger function `set_updated_at()` on every update, including soft deletes.
- Every new table with records gets both columns and a `BEFORE UPDATE` trigger that calls `set_updated_at()`.
- Both are returned by the API as read-only RFC 3339 timestamps in UTC.

## Consequences

- Records that existed before migration `0003` got the migration time as `created_at`.
- `updated_at` can't be forgotten in an `UPDATE` statement, because the trigger sets it.
