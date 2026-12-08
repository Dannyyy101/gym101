# 0036: Release builds use the production API

- **Date:** 2026-12-08
- **Status:** Accepted

## Context

The backend runs in production at `https://gym101-api.project101.tech` ([0034](0034-deploy-backend-via-infra.md)). The app should use it on a real iPhone. Until now both build configurations pointed `API_BASE_URL` to `http://localhost:8080` ([0016](0016-ios-offline-first-sync.md)), and the project had no development team, so it could not be signed for a device.

## Decision

- **`API_BASE_URL` per configuration:** Release uses `https://gym101-api.project101.tech`, Debug keeps `http://localhost:8080` for the simulator and the local backend (`backend/compose.yaml`).
- **Development team:** `DEVELOPMENT_TEAM = 7X5U7U9DN3` (Daniel Stöcklein, Personal Team) in both configurations, with automatic signing.
- **Install on the iPhone** from `ios/`, with the device id from `xcrun devicectl list devices`:

  ```sh
  xcodebuild -project Gym101.xcodeproj -scheme Gym101 -configuration Release \
    -destination 'id=<device id>' -derivedDataPath build \
    -skipPackagePluginValidation -skipMacroValidation \
    -allowProvisioningUpdates -allowProvisioningDeviceRegistration build
  xcrun devicectl device install app --device <device id> build/Build/Products/Release-iphoneos/Gym101.app
  ```

## Consequences

- Running the app from Xcode on a device uses the Debug configuration and therefore `localhost`, which the iPhone can't reach. A device build for real use is a Release build.
- With a Personal Team the provisioning profile expires after 7 days; after that the app no longer starts and has to be installed again. A paid Apple Developer account removes that limit and is needed for TestFlight and the App Store.
- The app on the iPhone and in the simulator (Debug) use different backends, so their data differs. Both sign in through the same Zitadel project.
