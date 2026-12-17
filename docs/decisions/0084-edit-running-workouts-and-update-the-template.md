# 0084: Add exercises to a running workout and update its template

- **Date:** 2026-12-17
- **Status:** Accepted, partly replaced by [0088](0088-delete-sets-and-exercises-during-a-workout.md) (sets and every exercise can be deleted during a workout)
- **Extends:** [0031](0031-running-workouts-from-templates.md) (the running workout), [0049](0049-workout-success-screen.md) (the success screen)
- **Replaces parts of:** [0031](0031-running-workouts-from-templates.md) ("Templates [...] are not changed by workouts")

## Context

Sets could already be added to a running workout, exercises couldn't. Added sets were also gone the next time, because the template stayed as it was (issue #81).

## Decision

- **"Add Exercise"** below the last exercise of the running workout opens the same exercise picker as the template form. The exercise is added at the end with one set (a left and a right row if it is tracked per side), prefilled with the values of the last time it was done. "Add Set" adds more.
- **An added exercise has its own controls**, because it has no template yet:
  - **Rest:** the line after each of its sets shows the rest time, "No Rest" at first. Tapping it offers the same rest times as the template form. "Add Set" copies the rest, and "Update Template" takes it into the template.
  - **Remove:** "⋯ → Remove Exercise" removes it with all its sets and stops a rest timer it started, like in the template form without asking.
  - Which exercises were added is stored in the running workout (`ActiveExerciseValue.isAdded`).
- **The question:** if a finished workout has sets or exercises its template doesn't have, the app asks "Update Template?" with "Update Template" and "Keep Original".
- **What counts:** only added sets and exercises that were done. Sets that aren't checked off are not saved with the workout, so they don't count either. A set tracked per side counts if one side is checked off, and is added with both sides.
- **Changed weights, reps, times and distances don't count.** A workout starts with the values of the last time anyway ([0031](0031-running-workouts-from-templates.md)).
- **"Update Template" only adds.** Added sets go after the exercise's last set, with their values and rest; added exercises go at the end. Nothing the template already has is changed or removed, so changes made to the template during the workout are kept.
- **The question is stored** (`TemplateUpdateRecord`, only on this device) when the workout is finished, until it is answered. It is asked on the success screen, or over the app if the workout was finished on Apple Watch ([0061](0061-apple-watch-trainings.md)) or the app was closed before answering. If the template was deleted, it isn't asked.

## Consequences

- Exercises that came from the template can't be removed during the workout, and their rest times are only changed in the template.
- Single added sets can't be removed. Left unchecked, they are dropped when finishing.
- An exercise or set that was deleted from the template during the workout but was still done counts as added.
- Apple Watch shows and logs added sets and exercises, but can't add any itself.
