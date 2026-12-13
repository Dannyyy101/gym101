# 0059: Morning sleep notification

- **Date:** 2026-12-10
- **Status:** Accepted. Limited to the morning by [0072](0072-sleep-notification-only-in-the-morning.md)
- **Builds on:** [0048](0048-local-notifications-foundation.md) (local notifications), [0039](0039-start-page-with-recovery-strain-and-sleep.md) (night and recovery)

## Context

Issue #39: a notification once the health data of the night has arrived. Notifications are local ([0048](0048-local-notifications-foundation.md)); the night and the recovery are computed on the device ([0039](0039-start-page-with-recovery-strain-and-sleep.md)).

## Decision

- **Woken by Apple Health.** At every launch the app observes sleep samples (`HKObserverQuery`) with HealthKit background delivery (`immediate`, entitlement `com.apple.developer.healthkit.background-delivery`). When Apple Watch or iPhone writes the night after waking up, iOS launches the app in the background.
- **When it is sent.** On every change the app computes today's summary like the Today page. It sends the notification if today has a night that ended after midnight (an evening nap, which counts as the next day's night, doesn't trigger it) and no notification was sent for today yet. The day of the last notification is kept in `UserDefaults`, so a night is announced once, also when more sleep data arrives later.
- **Retry.** If Apple Health can't be read (e.g. while the iPhone is locked), the app doesn't confirm the change to HealthKit, so HealthKit launches it again later.
- **Text (English, like the app):** a verdict by recovery level, then time asleep, recovery, and advice.
  - High: "Fully charged ⚡" / "7h 12m of sleep, 82% recovery. Go hit it hard today."
  - Medium: "Solid night 👊" / "7h 12m of sleep, 58% recovery. Train, but don't chase PRs."
  - Low: "Running on fumes 🪫" / "5h 40m of sleep, 24% recovery. Today is for recovery."
  - Without recovery (not enough nights with heart rate variability): "Good morning ☀️" / "You slept 7h 12m."
- **Tapping it opens the Today tab.**

## Consequences

- iOS decides when it launches the app in the background; the notification usually comes shortly after waking up, but not at a guaranteed time.
- A night written by a source later than another (e.g. iPhone before Apple Watch) is announced with the data of the first change; later data changes the Today page, not the notification.
- Without notification permission or Apple Health access, nothing is sent.
