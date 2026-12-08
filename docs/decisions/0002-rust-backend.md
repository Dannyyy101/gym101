# 0002: Rust backend with Axum, Rust-first API contract

- **Date:** 2026-12-08
- **Status:** Accepted
- **Supersedes:** the backend language and API contract parts of [0001](0001-backend-and-sync.md)

## Context

[0001](0001-backend-and-sync.md) chose a Swift server (Vapor) with a hand-written OpenAPI spec as the single source of truth. The backend should be written in Rust instead.

## Decision

- **Backend:** a Rust server built with Axum.
- **API contract:** Rust-first. DTOs and endpoints are defined in Rust with `utoipa` annotations. The OpenAPI spec is generated from them and committed to the repo.
- **iOS types:** the app's Swift types are still generated from that OpenAPI spec with `swift-openapi-generator`.
- **CI:** checks that the committed spec matches the Rust code, and runs `oasdiff breaking` against the previous spec.

Everything else from 0001 stays unchanged: PostgreSQL, the compatibility rules, and the offline-first sync design.

## Consequences

- The Rust types are the source of truth; the OpenAPI spec is a generated artifact and must never be edited by hand.
- App and server use different languages, so DTO mismatches are only caught through the generated spec. This is why the CI check for an up-to-date spec is required.
