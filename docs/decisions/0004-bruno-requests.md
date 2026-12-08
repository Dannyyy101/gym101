# 0004: Bruno request for every backend endpoint

- **Date:** 2026-12-08
- **Status:** Accepted, collection format and how requests are created superseded by [0005](0005-generated-openapi-and-bruno.md)

## Context

Backend endpoints need to be easy to call by hand during development.

## Decision

- Every backend endpoint has a matching request in the Bruno collection `backend/bruno/`.
- The collection uses the `.bru` file format.
- Requests use the `{{baseUrl}}` variable. The `local` environment sets it to `http://localhost:8080`, the backend from `backend/compose.yaml`.

## Consequences

- Adding or changing an endpoint always includes adding or updating its Bruno request (CLAUDE.md rule 6).
- Further environments (e.g. staging, production) can be added as new files in `backend/bruno/environments/`.
