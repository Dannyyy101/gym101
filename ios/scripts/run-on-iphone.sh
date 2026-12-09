#!/bin/sh
# Builds the app, installs it on a connected iPhone and launches it.
#
# Usage (from anywhere):
#   ios/scripts/run-on-iphone.sh            # Release: production API
#   ios/scripts/run-on-iphone.sh Debug      # Debug: API on localhost:8080
#
# The iPhone is the first paired physical iPhone. Set DEVICE_ID to pick another one
# (see `xcrun devicectl list devices`).

set -eu

CONFIGURATION="${1:-Release}"
BUNDLE_ID="com.gym101.Gym101"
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

echo "Installing …"
xcrun devicectl device install app --device "$DEVICE_ID" \
    "$IOS_DIR/build/Build/Products/$CONFIGURATION-iphoneos/Gym101.app" >/dev/null

echo "Launching …"
xcrun devicectl device process launch --device "$DEVICE_ID" "$BUNDLE_ID" >/dev/null

echo "Done."
