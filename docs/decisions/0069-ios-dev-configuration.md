# 0069: Dev configuration of the iOS app

- **Date:** 2026-12-11
- **Status:** Accepted

## Context

There is a dev backend ([0068](0068-dev-and-prod-environments.md)), but the iOS app only had Debug (local backend) and Release (production, [0036](0036-release-builds-use-the-production-api.md)).

## Decision

- **A third build configuration `Dev`**, a copy of Release with `API_BASE_URL = https://dev-gym101-api.project101.tech`, and the shared scheme `Gym101 Dev`.
- **A separate app, not a server switch inside the app.** Bundle ids `com.gym101.Gym101.dev` and `com.gym101.Gym101.dev.watchkitapp`, name "gym101 Dev". The app is offline first: switching the server of one local database would mix the data, pending changes and sync positions of both environments.
- **Own app icon** (`AppIcon-Dev`, iPhone and Watch): the icon of [0052](0052-app-icon.md) with an orange "DEV" below the "101" (gray in the tinted variant).
- **Same Zitadel project and redirect URI** as Release.
- `ios/scripts/run-on-iphone.sh Dev` installs it.

## Consequences

- Dev and production can be installed side by side. Each has its own database and Keychain entry, so each needs its own sign-in.
- Both apps use the same Apple Health data: a training recorded with the Dev watch app is saved to Health like a real one.
- A change to the Release build settings has to be made in Dev too.
- With a Personal Team the Dev app expires after 7 days like the Release app ([0036](0036-release-builds-use-the-production-api.md)).
