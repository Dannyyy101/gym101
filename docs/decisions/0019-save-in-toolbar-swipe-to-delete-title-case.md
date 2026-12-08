# 0019: Save in the toolbar, swipe to delete, Title Case

- **Date:** 2026-12-08
- **Status:** Accepted (page title placement replaced by [0020](0020-large-navigation-titles-and-empty-states.md))

## Context

Following [0018](0018-follow-apple-interaction-patterns.md), three places of the exercise screens worked differently from Apple's own apps: saving with a large button at the bottom of the form, no swipe to delete in the list, and sentence case in titles and buttons.

## Decision

- **Saving:** like Calendar, the create and edit sheets have "Cancel" on the top left and the confirm button on the top right: "Add" for a new exercise, "Done" when editing. The button is disabled while the form is invalid. There is no save button at the bottom of the form anymore.
- **Swipe to delete:** like Reminders and Notes, the exercise list is a SwiftUI `List`, and swiping a row to the left deletes it with the standard `onDelete`, without a confirmation (as in Apple's apps). The list draws iOS's own disclosure chevron, so `ExerciseRow` has none.
- **Page actions in the navigation bar:** like Reminders, Notes, and Contacts, actions of a pushed page (such as "+" for a new exercise, or "Edit") are system toolbar buttons in the navigation bar, in the same row and style as the back button. The page title stays in the content below.
- **Card look in lists:** `CardRowBackground` gives each list row the matching part of a `.card()` (rounded corners on the first and last row, border on the outer edges), so a `List` section looks like the app's other cards.
- **Capitalization:** following Apple's Human Interface Guidelines, titles, buttons, toggles, and value names use Title Case ("New Exercise", "Delete Exercise", "Track Each Side Separately", "Weight × Reps", "Lower Back"). Placeholders, hints, and messages that are sentences use sentence case ("No exercises yet. Tap + to create one.").

## Consequences

- Saving no longer needs scrolling to the end of the form.
- A swiped exercise is gone right away. It is synced like any other delete ([0016](0016-ios-offline-first-sync.md)).
- Lists that need swipe actions use `List` with `CardRowBackground` instead of a `VStack` inside `.card()`.
- Text that comes from the server (such as category names) is shown as the server sends it.
