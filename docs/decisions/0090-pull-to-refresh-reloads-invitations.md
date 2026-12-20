# 0090: Pull to refresh reloads invitations

- **Date:** 2026-12-20
- **Status:** Accepted
- **Extends:** [0063](0063-training-planning-calendar.md) (when invitations are loaded)

## Context

Received invitations were only loaded when the Training page's calendar appeared or the app became active. Pulling down on the Training page only reloaded runs, rides and swims from Apple Health, so a friend's new invitation only showed after leaving the app or the page ([#94](https://github.com/Dannyyy101/gym101/issues/94)).

## Decision

- **Pulling down on the Training page reloads the received invitations too**, at the same time as the workouts from Apple Health, like Apple's apps reload everything a page shows.

## Consequences

- An invitation still only shows once the invited friend pulls down, opens the page or returns to the app; there is no notification and no reloading in the background.
- A failed load (e.g. no connection) keeps the stored invitations, as before.
