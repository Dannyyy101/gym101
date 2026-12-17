# 0044: Stress and energy on the start page

- **Date:** 2026-12-09
- **Status:** Accepted. Energy and the heart rate variability part of the stress changed by [0085](0085-energy-starts-at-the-sleep-score.md)
- **Builds on:** [0039](0039-start-page-with-recovery-strain-and-sleep.md)

## Context

The start page should show the stress and the energy of the day. Apple Health has neither value, so both are computed on the device from data the app already reads. Nothing is sent to the server.

## Decision

- **Placement:** a "Stress and Energy" section below the rings card on the Today page, with a stress card and an energy card.
- **Stress (0–100):** one value per heart rate sample of the day, so the day shows as a dense line. Each is the mean of two parts, a part without data is left out:
  - Heart rate: 120 × ln(heart rate / resting heart rate baseline), within 0–100. The baseline is the mean of the daily resting heart rates of the 30 days before. It is 0 at the resting heart rate.
  - Heart rate variability: 100 minus the recovery part (`RecoveryCalculator.part`) of the latest variability reading (SDNN) at that time, against the mean of all readings of the 30 days before. It is 50 at the baseline, higher when the variability is lower.
  - Needs heart rates on the day and at least 4 earlier variability readings.
  - Current is the latest value, with the time it was taken. Highest, lowest, and average are over the day's values.
  - Levels: 0–33 low, 34–66 medium, 67–100 high, in traffic-light colors with green for low.
- **Energy (0–100 %):** the day's recovery score (the sleep score without recovery) minus 50 × the share of the highest strain reached so far, kept within 0–100. Without both scores it has no value.
- **Stress page:** tapping the stress card opens it. It shows the gauge, the latest heart rate variability and heart rate with their times, the day's values over 24 hours (a line in level colors, open at gaps, the night shaded), the time in each level, and three trends with the last 7 days.
  - Time in a level: a value counts until the next one, the last until now, at most 15 minutes each, so gaps add nothing. Time before the first reading counts for no level. Shares are of the time with a level.
  - Trends: stress score (mean of the day's readings), non-activity stress (readings outside workouts), sleep stress (readings while asleep). Each shows today's value with its level.
- **Display:** the stress card shows the latest value on a gauge of 40 ticks along a 270° arc, with highest, lowest, and average next to it. The energy card shows a bar of 30 segments with the percentage, colored by the recovery levels. Without data, values show "–".

## Consequences

- The heart rate variability part is carried forward from the latest reading, which Apple Watch records only a few times a day, so it can be hours old. Heart rate makes the line dense.
- Heart rate during workouts raises the stress; the non-activity average leaves workouts out.
- The formulas are this app's own. Changing a constant changes past values too, because nothing is stored.
