# 0072: Sleep notification only in the morning

- **Date:** 2026-12-12
- **Status:** Accepted
- **Builds on:** [0059](0059-morning-sleep-notification.md) (morning sleep notification)

## Context

Issue #61: besides the notification in the morning, a sleep notification arrived at 17:00. Apple Health wakes the app on every change to sleep data, also in the afternoon, and the app only checked whether today's night had been announced yet, not the time of day.

## Decision

- **The notification is sent only before 12:00** local time. A change to sleep data at or after noon sends nothing; the app confirms the change to HealthKit, so it isn't retried.
- Everything else of [0059](0059-morning-sleep-notification.md) stays: once per day, only for a night that ended after midnight.

## Consequences

- Sleep data that arrives after noon (sleeping in until noon, iPhone locked all morning) isn't announced; the Today page still shows it.
- Afternoon naps and late sleep data changes no longer send a notification.
