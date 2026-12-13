# 0081: Sports on the Training page and a shared calendar

- **Date:** 2026-12-13
- **Status:** Accepted
- **Extends:** [0063](0063-training-planning-calendar.md) (the calendar shows the workouts of every sport), [0038](0038-reading-apple-health-in-the-app.md) (two more types are read)

## Context

Besides strength trainings, the user runs, rides and swims (issue #73). Those should show on the Training page too. gym101 can't record them itself yet, and Apple's Workout app on Apple Watch and iPhone already records them well and saves them to Apple Health.

## Decision

- **A tab per sport.** Below the title of the Training page, a segmented control picks Strength, Run, Bike or Swim, like in Apple's apps ([0018](0018-follow-apple-interaction-patterns.md)). Strength is selected first.
- **Runs, rides and swims start only in Apple's Workout app for now.** gym101 has no start button for them. It reads the finished ones from Apple Health: workouts with the activity running, cycling or swimming, from any app. A note on each endurance tab says where they start.
- **One calendar for all sports.** The week strip and the selected day's section are the same on every tab. A day is *completed* if a strength workout or a run, ride or swim started on it. The day lists the finished strength workouts, then the runs, rides and swims, then the planned trainings, so a ride shows under the day also while Strength is selected. Planning ("+") still plans strength templates only.
- **Strength** shows the templates and the exercise library below the calendar, as before.
- **Run, Bike and Swim** show below the calendar:
  - "This Week" (Monday to Sunday of the current week): the distance, one bar per day, the number of workouts, their time without pauses, and the average over the workouts that have a distance: pace per kilometer for runs, speed in km/h for rides, pace per 100 m for swims.
  - "Recent": the last three workouts with date, time, distance and average. "See All" opens all workouts of the sport by month.
- **Names and units like the Workout app.** A workout is called by its sport and place: "Outdoor Run", "Indoor Cycle", "Pool Swim", "Open Water Swim". Runs and rides are in kilometers, swims in meters.
- **Reading.** The Training page reads all workouts from Apple Health when it appears, when the app becomes active, and on pull to refresh. Nothing is stored or synced. The app reads cycling and swimming distance in addition, because a workout's distance is only readable with access to its distance type.

## Consequences

- Without access to Apple Health, or on a device without it, the endurance tabs show no workouts.
- Runs, rides and swims are only on the device that reads them; friends don't see them yet (issue #74 posts them to the Feed).
- There is no weekly distance goal and no personal records.
- A run recorded by two apps (e.g. Workout and Strava) shows twice.
- Tapping a run, ride or swim opens nothing yet.
