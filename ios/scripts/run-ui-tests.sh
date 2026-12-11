#!/bin/sh
# Runs the UI tests on a new simulator, which is deleted afterwards (decision 0071).
# Needs the backend on localhost:8080 with an empty database, UI_TEST_EMAIL and UI_TEST_PASSWORD.
set -eu

: "${UI_TEST_EMAIL:?is not set}"
: "${UI_TEST_PASSWORD:?is not set}"

cd "$(dirname "$0")/.."

# a new simulator has no tokens in its Keychain and no local data
simulator=$(xcrun simctl create gym101-ui-tests "iPhone 17")
trap 'xcrun simctl delete "$simulator"' EXIT

# xcodebuild passes TEST_RUNNER_ variables to the tests, without the prefix
TEST_RUNNER_UI_TEST_EMAIL="$UI_TEST_EMAIL" \
TEST_RUNNER_UI_TEST_PASSWORD="$UI_TEST_PASSWORD" \
xcodebuild \
  -project Gym101.xcodeproj \
  -scheme Gym101 \
  -destination "id=$simulator" \
  -derivedDataPath build \
  -skipPackagePluginValidation \
  -skipMacroValidation \
  -collect-test-diagnostics never \
  test
