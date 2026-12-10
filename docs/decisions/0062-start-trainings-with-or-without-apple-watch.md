# 0062: Starting trainings with or without Apple Watch

- **Date:** 2026-12-10
- **Status:** Accepted
- **Extends:** [0061](0061-apple-watch-trainings.md)

## Context

A training started on the iPhone only got a workout session, with heart rate, energy, and a workout in Apple Health, once the user opened the watch app. It should start on the watch right away. A training must still be startable without the watch, for example when its battery is empty.

## Decision

- **The user picks the device when starting, like in Apple's Fitness app.** If an Apple Watch with the watch app is paired, "Start Workout" on the template page asks for "Start with Apple Watch" or "Start Without Apple Watch". Without such a watch it starts right away, as before.
- **"Start with Apple Watch"** starts the training on the iPhone and opens the watch app with a strength-training configuration (`HKHealthStore.startWatchApp`, `WatchAppLauncher`). The watch app starts its workout session immediately (`WKApplicationDelegate.handle(_:)`), at the training's start if the training has arrived already, otherwise at the current time. The training itself arrives through the link from [0061](0061-apple-watch-trainings.md). If the watch can't be reached, the training runs on the iPhone only.
- **"Start Without Apple Watch"** only starts the training on the iPhone. The training is still sent to the watch as before, so opening the watch app later shows it and starts the session from then on.
- If the training ends on the iPhone before it reaches the watch, the watch ends a session it already started. The workout is saved to Apple Health if the training was finished and discarded otherwise.

## Consequences

- Starting with Apple Watch takes one more tap when a watch is paired.
- Whether the watch is charged or in range is not known before starting. "Start with Apple Watch" on an unreachable watch quietly falls back to the iPhone only; the error is only logged.
