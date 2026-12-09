# 0058: Today switches after waking up

- **Date:** 2026-12-10
- **Status:** Accepted
- **Builds on:** [0039](0039-start-page-with-recovery-strain-and-sleep.md) (start page with recovery, strain, and sleep)

## Context

The days of the Today page are calendar days ([0039](0039-start-page-with-recovery-strain-and-sleep.md)). At midnight a new day starts that has no night yet (its night ends between 18:00 the evening before and 18:00 on the day), no recovery, and almost no strain or stress. Until the user slept, the Today page was empty and looked as if the user hadn't slept.

## Decision

- **Today shows the day before until the user woke up.** The Today page and its pages show the calendar day as soon as its night is recorded, otherwise the day before.
- **At 18:00 the day starts anyway,** when its night window ends, so the page doesn't stay on the day before when no night is recorded (no watch at night).
- **Days stay calendar days.** Strain, stress, energy, and workouts are still counted per calendar day; what happens after midnight counts for the new day and shows once it is shown. The 7-day charts are unchanged and include the new day.
- The title stays "Today".

## Consequences

- Between midnight and waking up, the page shows the previous day's complete values.
- A nap after 18:00 counts as the night of the next day ([0039](0039-start-page-with-recovery-strain-and-sleep.md)), so on such a day Today switches at midnight already.
- The day shown is decided when the page draws; at 18:00 it switches with the next load (app becomes active, pull to refresh).
