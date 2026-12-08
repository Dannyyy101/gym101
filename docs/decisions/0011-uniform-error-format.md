# 0011: Uniform error format

- **Date:** 2026-12-08
- **Status:** Accepted

## Context

Errors from the server's own code returned `{ "message": "..." }`, but errors from the framework (malformed JSON, unknown enum values, invalid path or query parameters, unknown routes, wrong methods) returned plain text or an empty body.

## Decision

- Every failing request returns a JSON body `{ "message": "..." }` (`ErrorResponse`), including `/health` when the database is down.
- Handlers read requests with the extractors from `backend/src/extract.rs` (`JsonBody`, `PathParams`, `QueryParams`) instead of Axum's `Json`, `Path`, and `Query`. They keep Axum's status code and message but return them as `ErrorResponse`.
- Unknown routes return `404` and wrong methods `405`, both as `ErrorResponse`.

## Consequences

- New handlers must use the extractors from `extract.rs`, otherwise their request errors are plain text again.
- Framework messages are passed on as they are, so their wording can change with Axum updates.
