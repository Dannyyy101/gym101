#!/bin/sh
# Builds the app, installs it on a connected iPhone and launches it.
#
# Usage (from anywhere):
#   ios/scripts/run-on-iphone.sh            # Release: production API
#   ios/scripts/run-on-iphone.sh Dev        # Dev: dev API, installed next to the Release app
#   ios/scripts/run-on-iphone.sh Debug      # Debug: API on localhost:8080
#
# The iPhone is the first paired physical iPhone. Set DEVICE_ID to pick another one
# (see `xcrun devicectl list devices`).

set -eu

CONFIGURATION="${1:-Release}"
IOS_DIR="$(cd "$(dirname "$0")/.." && pwd)"

first_physical_iphone() {
    devices_json="$(mktemp)"
    xcrun devicectl list devices --quiet --json-output "$devices_json" >/dev/null
    python3 -I -c '
import json, sys
devices = json.load(open(sys.argv[1]))["result"]["devices"]
for device in devices:
    hardware = device.get("hardwareProperties", {})
    if hardware.get("reality") == "physical" and hardware.get("deviceType") == "iPhone":
        print(hardware["udid"])
        break
' "$devices_json"
    rm -f "$devices_json"
}

bundle_id_of() {
    /usr/libexec/PlistBuddy -c 'Print :CFBundleIdentifier' "$1/Info.plist"
}

DEVICE_ID="${DEVICE_ID:-$(first_physical_iphone)}"
if [ -z "$DEVICE_ID" ]; then
    echo "No paired iPhone found. Connect it or set DEVICE_ID." >&2
    exit 1
fi

echo "Building $CONFIGURATION for $DEVICE_ID …"
xcodebuild \
    -project "$IOS_DIR/Gym101.xcodeproj" \
    -scheme Gym101 \
    -configuration "$CONFIGURATION" \
    -destination "id=$DEVICE_ID" \
    -derivedDataPath "$IOS_DIR/build" \
    -skipPackagePluginValidation \
    -skipMacroValidation \
    -allowProvisioningUpdates \
    -quiet \
    build

APP="$IOS_DIR/build/Build/Products/$CONFIGURATION-iphoneos/Gym101.app"

echo "Installing …"
xcrun devicectl device install app --device "$DEVICE_ID" \
    "$APP" >/dev/null

echo "Launching …"
xcrun devicectl device process launch --device "$DEVICE_ID" "$(bundle_id_of "$APP")" >/dev/null

echo "Done."
