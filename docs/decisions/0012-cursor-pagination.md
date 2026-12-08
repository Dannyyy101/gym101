# 0012: Cursor pagination instead of limit and offset

- **Date:** 2026-12-08
- **Status:** Accepted
- **Supersedes:** [0010](0010-pagination.md)

## Context

[0010](0010-pagination.md) introduced pagination with `limit` and `offset`. With offset pagination, items are repeated or skipped when items are added or deleted between two page requests. It was already clear that it would need replacing, which contradicts CLAUDE.md rule 4.

## Decision

- Paginated lists take the query parameters `limit` (1 to 100, default 50) and `cursor` (optional). Out-of-range limits and invalid cursors return `422`.
- The response is `{ "items": [...], "next_cursor": "..." | null, "total": <number of items across all pages> }`. To get the next page, the client sends `next_cursor` as `cursor`. `next_cursor` is `null` on the last page.
- The cursor is opaque to the client. It encodes the sort key of the last item of the page (base64url-encoded JSON). For exercises the sort key is `name` and `id`, and the next page starts after it with `(name, id) > (cursor.name, cursor.id)`.
- The server fetches one item more than the limit to know whether another page exists.
- The shared types live in `backend/src/pagination.rs` (`PageParams`, `PageRequest<K>`, `Page<T>`).

## Consequences

- Items added or deleted between page requests never cause repeats or gaps. Items added before the current position only show up when the list is loaded again from the start.
- Jumping to an arbitrary page number is not possible, only "next page". That fits endless scrolling in the app.
- The response of `GET /exercises` changed (`next_cursor` instead of offset paging). This is acceptable because no app version uses the API yet.
