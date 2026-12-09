# 0049: Success screen after finishing a workout

- **Date:** 2026-12-09
- **Status:** Accepted

## Context

Finishing a workout closed the running-workout sheet without any feedback ([0031](0031-running-workouts-from-templates.md)).

## Decision

- After "Finish", the same sheet switches from the running workout to a success screen. It confirms the workout was saved, shows time, sets, volume and the sets per exercise, and plays a short confetti animation once.
- "Done" closes the sheet. The screen cannot be swiped away, like the running workout.
- The screen is only shown directly after finishing; it is not restored after an app restart.

## Consequences

- The workout is already saved locally and queued for sync when the screen appears; it does not wait for the server.
- Confetti is drawn with SwiftUI `Canvas`, no dependency.
