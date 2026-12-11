# 0066: The running workout can be minimized

- **Date:** 2026-12-10
- **Status:** Accepted
- **Replaces parts of:** [0031](0031-running-workouts-from-templates.md) (the running workout screen can't be swiped away)

## Context

The running workout ([0031](0031-running-workouts-from-templates.md)) was a sheet that covered the app until the workout was finished or discarded. The app should stay usable during a workout, for example to track food or look up an exercise.

## Decision

- The sheet of the running workout can be swiped down (it shows a grabber). The workout and the rest timer keep running.
- While a workout runs, a bar above the tab bar shows its name and the time since it started. Tapping it opens the sheet again. This follows the mini player in Apple Music ([0018](0018-follow-apple-interaction-patterns.md)).
- The sheet opens by itself when a workout starts and after the app was restarted.
- "Start Workout" is disabled while a workout is running.
- The success screen still only closes with "Done".

## Consequences

- The bar takes space from the tab pages while a workout runs.
- The rest timer is only visible in the opened sheet.
