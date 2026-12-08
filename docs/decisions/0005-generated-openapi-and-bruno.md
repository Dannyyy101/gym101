# 0005: Generated OpenAPI spec and Bruno collection

- **Date:** 2026-12-08
- **Status:** Accepted
- **Supersedes:** the collection format and the hand-written requests of [0004](0004-bruno-requests.md)

## Context

[0004](0004-bruno-requests.md) required a Bruno request for every endpoint and wrote them by hand in the `.bru` format. The Bruno CLI can't create requests directly; it can only import a collection from an OpenAPI spec. [0002](0002-rust-backend.md) already decided that the spec is generated from the Rust code.

## Decision

- **Spec generation:** endpoints are documented with `utoipa` annotations and registered through `utoipa-axum`, so the server's routes and the spec come from the same code. The binary `openapi` (`cargo run -q --bin openapi`) prints the spec. It is committed as `backend/openapi.json`.
- **Bruno collection:** `backend/bruno/` is generated from `backend/openapi.json` with `bru import openapi`, in Bruno's default OpenCollection (YAML) format. Requests are grouped by OpenAPI tag and named by the endpoint's summary. The `servers` entry of the spec becomes the "Local development" environment with `baseUrl`.
- **Code structure:** the backend is a library crate (`src/lib.rs`) with two binaries: the server (`src/main.rs`) and the spec generator (`src/bin/openapi.rs`).

## Consequences

- Neither `openapi.json` nor `bruno/` is edited by hand. Both are regenerated after every endpoint change (commands in CLAUDE.md rule 6).
- Regenerating replaces the whole collection, so manual additions in Bruno (tests, extra environments) are lost.
