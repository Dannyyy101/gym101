# 0067: Checked-off sets and finished exercises turn green

- **Date:** 2026-12-10
- **Status:** Accepted

## Context

In the running workout ([0031](0031-running-workouts-from-templates.md)) a checked-off set only differed by its filled check button, in the black or white accent color. It was hard to see at a glance what is done.

## Decision

- A checked-off set row is tinted green and its check button is filled green.
- Once all sets of an exercise are checked off, its whole card is tinted green with a green border.
- Unchecking a set or adding a new one removes the green again.
- The green is the system green (`AppColor.completed`).

## Consequences

- Only the iPhone changes. Apple Watch already shows a green check mark per set, but does not mark finished exercises.
