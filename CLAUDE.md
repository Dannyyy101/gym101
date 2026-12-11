# CLAUDE.md

## Hard rules

### 1. Implement only what was asked

- Implement **only** what the user explicitly requested or what the ticket specifies. Nothing more.
- Do not add extra features, refactorings, files, dependencies, configuration, tests, or "nice-to-have" improvements that were not requested.
- If you notice something important that might be missing (e.g. a bug, a missing edge case, a security concern, a missing dependency), **do not implement it**. Point it out to the user instead and let them decide.

### 2. Everything in English

- All code, identifiers, comments, documentation, commit messages, and responses must be in English.

### 3. Every function does exactly one thing

- Each function has a single responsibility. If a function does more than one thing, split it into separate functions.

### 4. Write code that never has to be touched again

- Write code so that, once it is done, it never needs to be changed again.
- New requirements are met by adding new code (a new type, file, or function), not by editing existing, working code.
- Never add something you already know will have to be replaced or deprecated later. Build the lasting solution right away. If that isn't possible, point out the trade-off and let the user decide before building anything.

### 5. Record every decision in the repo

- Every decision (architecture, technology, conventions, product) is recorded in `docs/decisions/` as its own file `NNNN-short-title.md`, with date, status, context, decision, and consequences.
- Everything saved to Claude's memory is also recorded there.

### 6. Every backend endpoint has a Bruno request

- Every endpoint in `backend/` has a matching request in the Bruno collection `backend/bruno/`.
- Request bodies and path parameters have `example` values in the spec, so the generated requests work without editing.
- The collection is generated from the OpenAPI spec with the Bruno CLI and must never be edited by hand. After adding or changing an endpoint, regenerate the spec and the collection from `backend/`:

  ```sh
  cargo run -q --bin openapi > openapi.json
  rm -rf bruno && bru import openapi -s openapi.json -o . -n gym101 && mv gym101 bruno
  ```

### 7. Every feature has an issue, a branch, and a pull request

- Every feature has a GitHub issue. If there is none yet, create it before starting work.
- Always work on a dedicated branch, never directly on `main`.
- Every branch has a pull request that links the issue (e.g. `Closes #12` in the description).

## Project structure

- `backend/`: Rust/Axum backend with Dockerfile and `compose.yaml` for local development with Postgres.
- `backend/openapi.json`: OpenAPI spec, generated from the Rust code (never edit by hand).
- `backend/bruno/`: Bruno collection, generated from the OpenAPI spec (see rule 6).
- `docs/decisions/`: recorded decisions (see rule 5).
- `ios/`: SwiftUI iOS app (Xcode project `Gym101.xcodeproj`). See `ios/README.md` for how to build and run it in a simulator from the command line.
