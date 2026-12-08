# 0010: Pagination with limit and offset

- **Date:** 2026-12-08
- **Status:** Superseded by [0012](0012-cursor-pagination.md)

## Context

`GET /exercises` returned all exercises at once.

## Decision

- Paginated lists take the query parameters `limit` (1 to 100, default 50) and `offset` (0 or more, default 0). Values out of range return `422`.
- The response is an object: `{ "items": [...], "total": <number of items across all pages> }`.
- The order must be stable, so every paginated query orders by a unique key last (e.g. `ORDER BY name, id`).
- `GET /exercises` is paginated. `GET /categories` is not, because it only has a few entries.
- The shared types live in `backend/src/pagination.rs` (`PageParams`, `Page<T>`).

## Consequences

- The response of `GET /exercises` changed from an array to an object. This breaks compatibility, which is acceptable because no app version uses the API yet.
- With offset pagination, items can be skipped or repeated if exercises are added or deleted while paging. For syncing, a separate mechanism based on `version` is used (see [0001](0001-backend-and-sync.md)).
