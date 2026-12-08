# 0003: Backend setup, container image, and health endpoint

- **Date:** 2026-12-08
- **Status:** Accepted

## Context

The Rust/Axum backend from [0002](0002-rust-backend.md) needs a first working setup: database access, a container image, a local development environment with Postgres, and a health endpoint that Kubernetes will use later.

## Decision

- **Location:** the backend lives in `backend/` (crate `gym101-backend`).
- **Database access:** `sqlx` with the Postgres driver and the Tokio runtime. The connection pool connects lazily, so the server starts even when the database is not reachable yet. Waiting for a connection times out after 2 seconds.
- **Configuration:** environment variables. `DATABASE_URL` is required; `PORT` is optional and defaults to 8080.
- **Health endpoint:** `GET /health` runs `SELECT 1` against the database. It returns `200 ok` if the database is reachable and `503 database unavailable` if not.
- **Container image:** multi-stage Dockerfile. It builds with `rust:1-slim-trixie` and runs on `gcr.io/distroless/cc-debian13:nonroot` (no shell, non-root user).
- **Local development:** `backend/compose.yaml` runs the backend and Postgres 18. Postgres is exposed on host port 5433, because 5432 is already used by another local Postgres.

## Consequences

- The image is small (about 60 MB) and has no shell. Debugging inside the container is not possible, and a Docker health check cannot use `curl`.
- Because `/health` depends on the database, it suits a Kubernetes readiness probe. Used as a liveness probe, it would restart the backend whenever the database is down.
