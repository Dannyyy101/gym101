# 0080: Weight tracking in Apple Health

- **Date:** 2026-12-12
- **Status:** Accepted, partly replaced by [0087](0087-ask-for-apple-health-access-only-at-launch.md) (write access is requested at launch)
- **Replaces parts of:** [0038](0038-reading-apple-health-in-the-app.md) (the app only reads Apple Health)

## Context

Users want to log their body weight in the app, and the weights should be saved to Apple Health ([#45](https://github.com/Dannyyy101/gym101/issues/45)). Until now the app only read Apple Health and stored no weights of its own. Many users already have weights in Apple Health from a smart scale or another app.

## Decision

- **Apple Health is the store.** A logged weight is saved as a body mass sample in Apple Health and nowhere else: no SwiftData record, no backend table, no sync. The app reads the weights back from Apple Health, so it also shows weights from other apps and scales.
- **Writing to Apple Health.** `HealthStore` can now write: `requestWriteAccess(to:)` asks for write access to types, and `save(_:of:at:)` saves a value of a quantity type in the type's unit. The app only asks for write access to body mass, and only when the user adds a weight for the first time (HealthKit shows its sheet then), not on launch. `NSHealthUpdateUsageDescription` explains it. This replaces "The app reads Apple Health and writes nothing to it" of 0038; workouts are still not written. The rest of [#6](https://github.com/Dannyyy101/gym101/issues/6) stays open.
- **Health page.** A "Body" section on the Health page ([0086](0086-biological-age-on-the-health-page.md)) shows a weight card: the newest weight in kg and its day, or "No data". Tapping it opens the weight page.
- **Weight page.** Like Apple Health's data list: a large title "Weight", all weights newest first with their day and time, a "+" button in the navigation bar, and "No Weight" as the empty state.
- **Add Weight sheet.** Weight in kg and the date and time (not in the future), with "Cancel" and "Add" in the toolbar ([0019](0019-save-in-toolbar-swipe-to-delete-title-case.md)). If saving fails, for example because write access was denied, the sheet stays open and says where to allow it.
- **Units.** Weights are entered and shown in kilograms with one decimal.

## Consequences

- Weights never reach the backend, so friends, the feed, and the MCP server can't see them. Uploading them would be part of the Health upload ([#8](https://github.com/Dannyyy101/gym101/issues/8)).
- Without Apple Health (some iPads) or with write access denied, weights can't be logged.
- Weights can't be edited or deleted in the app yet; the user does that in the Health app.
- Users who weigh themselves in pounds see and enter kilograms.
