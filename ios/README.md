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
  build
```

The built app ends up at `build/Build/Products/Debug-iphonesimulator/Gym101.app`.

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

### Useful extras

```sh
# Take a screenshot of the running simulator
xcrun simctl io "iPhone 17" screenshot screenshot.png

# Shut down the simulator
xcrun simctl shutdown "iPhone 17"
```
