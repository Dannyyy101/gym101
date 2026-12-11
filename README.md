# gym101

gym101 is a strength training and nutrition app for iPhone and Apple Watch, with its own backend.

## Features

- **Training:** exercises, workout templates, running workouts with a rest timer, and a training calendar.
- **Apple Watch:** start trainings and log sets on the watch, with heart rate and energy saved to Apple Health.
- **Nutrition:** food tracking based on Open Food Facts.
- **Health:** recovery, strain, sleep, stress, and energy from Apple Health.
- **Friends:** usernames, friendships, and a workout feed with likes and reactions.
- **Offline-first:** the app stores data on the device and syncs it with the backend.
- **AI assistants:** an MCP server lets assistants such as Claude read and change your data.

## Tech stack

| Part | Technology |
|---|---|
| iOS app (iOS 18+) | SwiftUI, SwiftData |
| Watch app (watchOS 11+) | SwiftUI, HealthKit, Watch Connectivity |
| Backend | Rust, Axum, sqlx, PostgreSQL |
| API contract | OpenAPI, generated from the Rust code; the Swift client is generated from it |
| Sign-in | Google via Zitadel |
| Deployment | GitHub Actions, container image on GHCR, Argo CD |

## Repository layout

| Path | Content |
|---|---|
| `backend/` | Backend, database migrations, `compose.yaml` for local development |
| `backend/openapi.json` | API spec (generated, do not edit) |
| `backend/bruno/` | Bruno collection (generated, do not edit) |
| `ios/Gym101/` | iPhone app |
| `ios/Gym101Watch/` | Apple Watch app |
| `ios/Shared/` | Code used by both apps |
| `docs/decisions/` | Recorded decisions |
| `docs/plans/` | Implementation plans |

## Getting started

You need Docker for the backend, and Xcode 27 with an iOS simulator runtime for the app.

1. Start the backend and Postgres:

   ```sh
   cd backend
   docker compose up -d --build
   ```

   The backend listens on `http://localhost:8080`. There is no local Zitadel; it checks tokens of the real instance.

2. Build and run the app in a simulator: see [ios/README.md](ios/README.md). Debug builds use the local backend.

To run the app on a connected iPhone:

```sh
ios/scripts/run-on-iphone.sh          # Release: production API
ios/scripts/run-on-iphone.sh Debug    # Debug: API on localhost:8080 (on the iPhone itself)
```

Configuration, access tokens for Bruno, and the MCP server are described in [backend/README.md](backend/README.md).

## Development

Build and test the backend (needs a stable Rust toolchain), from `backend/`:

```sh
cargo build
cargo test
```

After adding or changing an endpoint, regenerate the spec and the Bruno collection, from `backend/` (needs the Bruno CLI):

```sh
cargo run -q --bin openapi > openapi.json
rm -rf bruno && bru import openapi -s openapi.json -o . -n gym101 && mv gym101 bruno
```

To load foods from an Open Food Facts CSV export (`.csv` or `.csv.gz`) into a database the backend has started against once:

```sh
DATABASE_URL=postgres://gym101:gym101@localhost:5432/gym101 \
  cargo run --release --bin import_foods -- <export file>
```

The project rules are in [CLAUDE.md](CLAUDE.md). Every decision is recorded in [docs/decisions/](docs/decisions/).

## CI and deployment

| Trigger | Result |
|---|---|
| Pull request | Backend build and tests, iOS app build |
| Push to `main` with backend changes | Deploy to dev (`https://dev-gym101-api.project101.tech`) |
| Tag `v*` | Deploy to production (`https://gym101-api.project101.tech`) |

To release:

```sh
git tag v1.0.0 && git push origin v1.0.0
```
