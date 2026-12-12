# 0074: Progress chart per exercise

- **Date:** 2026-12-12
- **Status:** Accepted

## Context

Users want to see their progress per exercise, in a workout template and during a workout ([#52](https://github.com/Dannyyy101/gym101/issues/52)). The issue left open which value the chart shows.

## Decision

- **Entry point:** a "Progress" button at the bottom of every exercise card, on the template detail page and in the running workout (there next to "Add Set"). It opens a sheet. The template form has no such button.
- **Metric:** one point per finished workout, the best set of the exercise in it. Weight × reps: heaviest weight. Reps: most reps. Time: longest time. Distance: farthest distance. Both sides of a per-side exercise count together.
- **Time ranges:** 30 days (default), 3 months, 1 year, ending now.
- **Data:** the finished workouts on the device, so it works offline and needs no backend endpoint.

## Consequences

- Heaviest weight doesn't show progress from more reps at the same weight. Estimated 1RM or volume can be added as further metrics.
- The running workout is not part of the chart until it is finished.
