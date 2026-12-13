# 0083: Training streak

- **Date:** 2026-12-13
- **Status:** Accepted
- **Extends:** [0063](0063-training-planning-calendar.md) (the streak counts its planned trainings)

## Context

The user wants to see that they haven't skipped a training (issue #79).

## Decision

- **What counts:** planned trainings in a row that were done. A planned training is done when a workout from its template starts on its day, as in the calendar (decision 0063).
- **What ends it:** a planned training whose day has passed without a workout resets the streak to 0. Rest days don't break it. A training planned for today that is still open doesn't break it either; it counts once it is done.
- **What doesn't count:** workouts without a planned training, runs, rides and swims, and invitations not answered yet. Accepted invitations count like the user's own plans; declined ones are not planned (decision 0063).
- **A day with a skipped training counts as a whole:** if one training of a day was skipped, the streak ends there, also if another one of that day was done, because the app doesn't know their order.
- **Place:** a row with a flame, the number and "trainings in a row" between the sport picker and the week strip of the Training page, on every sport tab.
- **Calculation:** only on the device, from the synced planned trainings and workouts and the stored invitations. It goes back day by day from today to the earliest day with a planned training. Nothing is stored or synced.

## Consequences

- Friends don't see each other's streaks.
- Deleting or moving a past planned training changes the streak, because it is always calculated from the current plan.
- A long history of plans makes the calculation longer; it runs only when the plans, invitations, templates or workouts change.
