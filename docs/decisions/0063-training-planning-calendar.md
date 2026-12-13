# 0063: Training planning calendar

- **Date:** 2026-12-10
- **Status:** Accepted, partly replaced by [0064](0064-copy-invited-templates.md) (which exercises an invited friend trains), extended by [0081](0081-training-sports-and-shared-calendar.md) (the calendar shows every sport)

## Context

The Training page gets a calendar (issue #17): a week strip, the trainings of the selected day, planned and repeating trainings, and invitations to friends.

## Decision

- **Place:** the calendar is at the top of the Training page. The strip pages by week (Monday first) from 26 weeks ago to 52 weeks ahead. A day is *completed* if a workout started on it, otherwise *planned* if a training is on it, otherwise a *rest day*.
- **What can be planned:** workout templates only. A planned training is on a calendar day, without time or time zone. If its template is deleted, it is no longer shown, also to invited friends.
- **Completion:** a planned training counts as done when a workout from the same template starts on that day. Each workout counts for one planned training. It can only be started from the calendar on its day.
- **Repeating:** the options of Apple Calendar (daily, weekly, monthly, yearly, every N, weekdays, days of the month, "on the second Tuesday", months, optional end date). Weeks start on Monday. Days that don't match the rule are not occurrences, also not the start date.
- **Single occurrences:** a series stores exceptions (moved, other template, removed). "All future" ends the series the day before and creates a new one with `continues_id`; the server then copies the invitations and answers. A changed repeat rule applies to all future trainings only.
- **Sync:** planned trainings are a synced record type (`planned_training`, user scope, decision 0021). They have no REST CRUD endpoints. The repeat rule and exceptions are stored as JSON. Only the clients work out the days.
- **Invitations:** online REST resources like friendships (decision 0042), not synced. Only friends can be invited, while planning a training or later on its page; an invitation covers the whole series. Invitations picked while planning are sent right after the training is synced; if that fails, the training stays planned and the app says so. The invited friend sees the owner's live plan and template, so changes and cancellations reach them, and can accept, decline, and start the training from those exercises. The app keeps the last loaded invitations for offline display. Ending the friendship hides them.

## Consequences

- Inviting, answering, and seeing answers need a connection.
- Invited friends learn of an invitation only by seeing it on its day; there is no list of open invitations and no notification.
- A new client that shows planned trainings has to implement the repeat rules itself.
