# 0038: Reading Apple Health in the app

- **Date:** 2026-12-09
- **Status:** Accepted, partly replaced by [0080](0080-weight-tracking-in-apple-health.md) (the app writes body weight to Apple Health) and [0082](0082-post-runs-rides-and-swims-to-the-feed.md) (finished runs, rides and swims leave the device as Feed posts), extended by [0087](0087-ask-for-apple-health-access-only-at-launch.md) (write access is requested at launch too)
- **Extends:** [0021](0021-sync-core-for-all-data-types.md) (Apple Health is not part of the sync)

## Context

The app should have the user's Apple Health data available: activity, body measurements, heart, sleep, workouts, and nutrition (issue #4). Uploading the data to the backend was planned as well, but is postponed. Daily totals such as steps must match what Apple Health and Fitness show; summing the raw samples counts steps twice when iPhone and Apple Watch both record them.

## Decision

- **Read only.** The app reads Apple Health and writes nothing to it, not even finished gym101 workouts, so the user's real Health data isn't filled with wrong entries.
- **One list of types.** `HealthDataType.all` lists every type the app reads, each quantity type with a fixed unit:
  - Activity: steps, active energy, resting energy, walking and running distance, exercise minutes, flights climbed
  - Body: body mass, body fat percentage, lean body mass, height
  - Heart: heart rate, resting heart rate, heart rate variability (SDNN), walking heart rate average, VO₂max
  - Sleep: sleep analysis
  - Workouts: all workouts
  - Nutrition: dietary energy, protein, carbohydrates, fat, water

  A new type is one more entry. The app also reads the date of birth, for the maximum heart rate ([0039](0039-start-page-with-recovery-strain-and-sleep.md)).
- **Ask on launch.** The app asks for read access to all types every time it launches. HealthKit only shows its sheet for types it hasn't asked about yet: on the first launch, and again after an update adds a type. The sheet shows the system's own UI, with no explanation screen before it.
- **`HealthStore`** wraps `HKHealthStore` and is available to every view through the environment (`\.healthStore`). It offers:
  - the samples of a type in a time interval, oldest first
  - the daily totals of a cumulative type (steps, energy, distance, …), computed by HealthKit's statistics query, which removes the overlap of several sources like Apple Health does
- **Entitlement.** The app has the HealthKit capability (`Gym101.entitlements`) and explains the read access in `NSHealthShareUsageDescription`.
- **Upload postponed.** Uploading the data to the backend (tables, endpoints, an anchored upload per type, background delivery) is not built now. The unfinished work is kept on the branch `feature/health-data-upload`.

## Consequences

- Health data stays on the device; nothing leaves it, so no privacy policy for Health data on the server is needed yet.
- HealthKit doesn't tell apps whether read access was denied: a denied type reads as empty.
- Daily totals use the device's current time zone for day boundaries.
- Devices without Apple Health (some iPads) skip the request and read nothing.
- Signing the app for a device needs the HealthKit capability on the App ID; automatic signing in Xcode adds it.
