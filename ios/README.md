# Gym101 iOS App

Minimal SwiftUI app. Requires Xcode (incl. command line tools) and an iOS simulator runtime.

## Run the app in a simulator from the command line

All commands are run from this `ios/` folder.

### 1. Pick a simulator

List the available simulators:

```sh
xcrun simctl list devices available
```

The examples below use `iPhone 17`. Replace it with any device name from the list.

### 2. Build the app

```sh
xcodebuild \
  -project Gym101.xcodeproj \
  -scheme Gym101 \
  -configuration Debug \
  -destination 'platform=iOS Simulator,name=iPhone 17' \
  -derivedDataPath build \
  -skipPackagePluginValidation \
  -skipMacroValidation \
  build
```

The built app ends up at `build/Build/Products/Debug-iphonesimulator/Gym101.app`.

The API client is generated at build time from `Gym101/openapi.json` (a symlink to the repo's `backend/openapi.json`) by the OpenAPI generator build plugin. `-skipPackagePluginValidation -skipMacroValidation` allows the plugin to run from the command line. In Xcode, confirm "Trust & Enable" once when it asks.

### 3. Boot the simulator

```sh
xcrun simctl boot "iPhone 17"
open /Applications/Xcode.app/Contents/Applications/DeviceHub.app
```

`xcrun simctl boot` fails with "Unable to boot device in current state: Booted" if the simulator is already running. That's fine.

The second command opens DeviceHub, which shows the simulator window. Since Xcode 27, DeviceHub replaces the old `Simulator.app`, so `open -a Simulator` no longer works.

### 4. Install and launch the app

```sh
xcrun simctl install "iPhone 17" build/Build/Products/Debug-iphonesimulator/Gym101.app
xcrun simctl launch "iPhone 17" com.gym101.Gym101
```

### 5. Run the backend for syncing

The app stores exercises on the device and syncs them with the backend from the build setting `API_BASE_URL`: `http://localhost:8080` in Debug, the production backend `https://gym101-api.project101.tech` in Release (decision 0036), and the dev backend `https://dev-gym101-api.project101.tech` in Dev (decision 0069). Without the backend the app still works, it just doesn't sync. To start the backend, run this from `backend/`:

```sh
docker compose up -d --build
```

### 6. Sign in

The app signs in with Google through Zitadel (decision 0022). The build settings below are written to `Info.plist` and set in the project for Debug, Dev and Release. The `REPLACE_WITH_…` values come from the Zitadel setup (section "Zitadel: Login für gym101" in `infra/argocd/README.md`):

| Build setting | Value |
|---|---|
| `AUTH_ISSUER` | `https://auth.project101.tech` |
| `AUTH_CLIENT_ID` | Client id of the application "Gym101 iOS" |
| `AUTH_PROJECT_ID` | Resource id of the project `gym101` (the audience the backend checks) |
| `AUTH_GOOGLE_IDP_ID` | Id of the Google identity provider |

Until someone has signed in, the app shows only the sign-in page. Tokens are kept in the Keychain, which survives deleting the app. To start over in the simulator, reset its Keychain:

```sh
xcrun simctl keychain "iPhone 17" reset
```

### 7. Run the Apple Watch app

The iOS app embeds the watch app (target `Gym101Watch`, decision 0061). Building the `Gym101` scheme builds both. In the simulator, use an iPhone that has a paired Apple Watch (`xcrun simctl list pairs`) and install the watch app on the watch yourself:

```sh
xcrun simctl boot "Apple Watch Ultra 4 (49mm)"
xcrun simctl install "Apple Watch Ultra 4 (49mm)" build/Build/Products/Debug-iphonesimulator/Gym101.app/Watch/Gym101Watch.app
xcrun simctl launch "Apple Watch Ultra 4 (49mm)" com.gym101.Gym101.watchkitapp
```

The watch shows the templates once the iPhone app has sent them. Open the iPhone app to send them.

### 8. Run the Dev app on the iPhone

The scheme `Gym101 Dev` builds the app against the dev backend (decision 0069). It installs as its own app "gym101 Dev" next to the production app, with its own data and sign-in. Pick the scheme in Xcode, or run:

```sh
scripts/run-on-iphone.sh Dev
```

### 9. Run the UI tests

The UI tests (decision 0071) sign in at Zitadel with email and password and use the backend on `localhost:8080`. They need an empty database. A second Compose project gives them their own, so your development data stays. From `backend/`:

```sh
docker compose down
docker compose -p gym101-ui-tests up -d --build --wait
```

Then from this folder, with the credentials of the test user:

```sh
UI_TEST_EMAIL=... UI_TEST_PASSWORD=... scripts/run-ui-tests.sh
```

Afterwards, delete the test database from `backend/`:

```sh
docker compose -p gym101-ui-tests down -v
```

The test user is a Zitadel user with a password, a verified email, no forced password change, and no multi-factor prompt. In CI, the credentials are the repository secrets `UI_TEST_EMAIL` and `UI_TEST_PASSWORD`.

### Useful extras

```sh
# Take a screenshot of the running simulator
xcrun simctl io "iPhone 17" screenshot screenshot.png

# Shut down the simulator
xcrun simctl shutdown "iPhone 17"
```
