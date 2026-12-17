# 0088: Delete sets and exercises during a workout

- **Date:** 2026-12-17
- **Status:** Accepted
- **Replaces parts of:** [0084](0084-edit-running-workouts-and-update-the-template.md) (only added exercises can be removed, sets can't)

## Context

During a running workout, sets couldn't be deleted at all, and "Remove Exercise" only existed for exercises added during the workout ([#90](https://github.com/Dannyyy101/gym101/issues/90)).

## Decision

- **Swipe a set to the left to delete it.** A short swipe shows a trash button, a full swipe deletes the set right away, like in Apple's lists ([0018](0018-follow-apple-interaction-patterns.md)). A set tracked per side is deleted with both sides.
- **Deleting an exercise's only set removes the exercise.**
- **"⋯ → Remove Exercise" is there for every exercise**, also the ones from the template. Like before, it doesn't ask first.
- **SwiftUI's own swipe actions.** Rows outside a `List` can be swiped since iOS 27 (`swipeActionsContainer()`). The app supports iOS 18 and later, so before iOS 27 tapping the set number offers "Delete Set" instead, like in the template form.
- **An exercise keeps its id.** It is identified by the id of the first set it had; once that set is deleted, the id is stored in the exercise (`ActiveExerciseValue.deletedFirstSetID`).

## Consequences

- The template never loses anything: deleted sets and exercises are there again the next time.
- A set that replaces a deleted one doesn't count as added, because only sets beyond the template's number do ([0084](0084-edit-running-workouts-and-update-the-template.md)).
- If the template has the same exercise twice and the first one is removed, the second one is compared with the first one's sets, so "Update Template?" can be asked although nothing was added.
- Deleting can't be undone.
- Apple Watch shows the change, but can't delete sets or exercises itself.
