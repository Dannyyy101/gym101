# 0037: CI for pull requests

- **Date:** 2026-12-08
- **Status:** Accepted

## Context

Since [0034](0034-deploy-backend-via-infra.md), every backend change on `main` goes to production without a manual step. Pull requests should show before merging whether the backend and the iOS app still build and whether the tests pass.

## Decision

- **One workflow, `.github/workflows/ci.yaml`, on every pull request**, with two jobs. There are no path filters: both jobs run for every pull request, also when only one part changed. A change to `backend/openapi.json` affects the iOS app too (the API client is generated from it), so the iOS build must not depend on the changed paths.
- **Backend:** `cargo build --locked` and `cargo test --locked` in `backend/` on `ubuntu-latest` with the latest stable Rust, like the image (`rust:1`). `--locked` fails if `Cargo.lock` doesn't match `Cargo.toml`, as in the image build.
- **iOS:** `xcodebuild build` of the scheme `Gym101` for `generic/platform=iOS Simulator` on the runner `xcode-27`, the same Xcode major version as local development. A simulator build needs no signing. The scheme isn't committed; `xcodebuild` creates it. There is no test target yet, so the job only builds.
- **Concurrency:** a new push to a pull request cancels the running CI of the previous push.

## Consequences

- The backend has no tests yet; `cargo test` runs none until some are added. Tests that need Postgres also need a database service in the job.
- Once the app gets a test target, the iOS job has to run `xcodebuild test` with a concrete simulator instead of `build`.
- Without caching, every run builds the Rust dependencies and the Swift packages from scratch.
- Nothing requires the checks to pass before merging; making them required is a branch protection setting on GitHub.
