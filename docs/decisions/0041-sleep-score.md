# 0041: Sleep score

- **Date:** 2026-12-09
- **Status:** Accepted
- **Builds on:** [0039](0039-start-page-with-recovery-strain-and-sleep.md)

## Context

The sleep ring and page only showed the time asleep. Like recovery and strain, sleep should show a computed score.

## Decision

- **Sleep score (0–100 %)** from three parts, each scored 0–100:
  - Duration: time asleep against the 8-hour need, at most 100.
  - Efficiency: time asleep against the time in bed, full score from 90 %.
  - Restorative sleep: share of deep and REM in the time asleep, full score from 40 %.
- **Weights:** duration 0.5, efficiency 0.25, restorative sleep 0.25. Without sleep stages (sources that only record "asleep"), restorative sleep is left out and the other two weigh more.
- **Display:** the ring on the Today page and on the Sleep page shows the score in %. The time asleep moves to the "Last Night" card and the ring caption.
- Recovery keeps using the share of the sleep need slept as its sleep part (0039).

## Consequences

- The score is computed anew on every load, so changing a constant changes past scores too.
