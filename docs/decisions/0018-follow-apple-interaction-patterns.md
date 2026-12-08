# 0018: Follow Apple's interaction patterns

- **Date:** 2026-12-08
- **Status:** Accepted

## Context

A "Delete exercise" text button at the bottom of the exercise detail page looked out of place. Users already know how Apple's own apps handle such actions, so copying those patterns makes the app intuitive without explanation.

## Decision

- For functional UI (where actions live, how they are confirmed, navigation, editing, deleting), the app follows how Apple's own apps already solve it. The visual style (colors, cards, typography) stays the app's own "Glut" design.
- Deleting an exercise follows Contacts and Calendar: the detail page only has "Edit". The edit sheet ends with a separate full-width row with red text ("Delete Exercise", `DestructiveRowButton`). Tapping it asks for confirmation in an action sheet. After deleting, the sheet closes and the app goes back to the list.
- Destructive actions use the system red (`AppColor.destructive`), not the orange accent, so they read as "delete" like everywhere in iOS.

## Consequences

- New screens are checked against the matching Apple app pattern before they are built.
- Deleting takes one more step (Edit, then Delete), the same as in Contacts and Calendar.
