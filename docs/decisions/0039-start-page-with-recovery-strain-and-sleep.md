# 0039: Start page with recovery, strain, and sleep

- **Date:** 2026-12-09
- **Status:** Accepted. Extended by [0058](0058-today-switches-after-waking-up.md) (which day Today shows)
- **Builds on:** [0038](0038-reading-apple-health-in-the-app.md) (reading Apple Health)

## Context

The start page (Today tab) should show strain, recovery, and sleep, each with its own page with more information (issue #9). All three are computed on the device from Apple Health data. Nothing is sent to the server.

## Decision

- **Start page:** one card at the top with three rings in a row, in the order Recovery, Strain, Sleep. Each ring shows its value in the middle and its name below, and opens its page when tapped. Without data, a ring shows "–" on an empty track.
- **Colors:** recovery uses traffic-light colors (`AppColor.recoveryHigh`, `recoveryMedium`, `recoveryLow`, the system's green, yellow, and red), strain uses the accent, and sleep uses the secondary accent.
- **Strain (0–21):** computed from today's heart rate samples since midnight.
  - Each sample counts until the next one, but at most 10 minutes, so gaps when the watch isn't worn add nothing.
  - Zones are shares of the maximum heart rate: zone 1 is 50–60 %, up to zone 5 at 90–100 %.
  - Load = minutes in each zone × the zone number.
  - Strain = 21 × (1 − e^(−load / 250)): each point is harder to reach than the one before.
  - Maximum heart rate = 208 − 0.7 × age (Tanaka), using the date of birth from Apple Health, or 190 bpm without it.
  - A day without heart rate samples has no strain.
- **Sleep:**
  - The night of a day is the sleep that ends between 18:00 the evening before and 18:00 on that day.
  - When several sources recorded it (e.g. iPhone and Apple Watch), only the source with the most time asleep counts, so nothing is counted twice.
  - Asleep time is the sum of the REM, core, deep, and unspecified sleep stages. The sleep need is a fixed 8 hours.
- **Recovery (0–100 %):** computed from three parts, each scored 0–100.
  - Heart rate variability: last night's mean SDNN while asleep (20:00–8:00 without sleep data), compared to the mean of the nights of the 30 days before.
  - Resting heart rate: the day's resting heart rate compared to the mean of the 30 days before. Lower is better.
  - Sleep: share of the 8-hour need that was slept.
  - A comparison scores 50 + 120 × ln(value / baseline), kept within 0–100. 10 % better than the baseline scores about 61, 10 % worse about 37.
  - Weights: heart rate variability 0.5, resting heart rate 0.2, sleep 0.3. A part without data is left out and the others weigh more.
  - Recovery needs last night's heart rate variability and at least 4 earlier nights with it.
  - Levels: 67–100 % high, 34–66 % medium, 0–33 % low. Each level has a sentence of advice.
- **Pages** (large title, cards like the other pages):
  - *Recovery:* the ring with the advice, the three parts with their 30-day averages, and the last 7 days as bars in level colors.
  - *Strain:* the ring, minutes per heart rate zone, active energy and the day's workouts, and the last 7 days.
  - *Sleep:* the ring with time asleep, bedtime, wake-up, time in bed, the stages over the night with the time in each stage (only for sources that record stages), and the last 7 nights.
  - Without enough data, a page shows the system empty state with what is missing.
- **Loading:** the Today page reads Apple Health when it appears, when the app becomes active, and on pull to refresh. It uses one query per type, covering the last 7 days, or 37 days for the baselines, and computes the days in memory. The score pages show the data the Today page loaded.

## Consequences

- Recovery and the sleep stages need an Apple Watch worn at night; strain needs heart rates, i.e. a watch during the day.
- The scores are this app's own formulas. Changing a constant (load scale, weights, sleep need) changes past scores too, because nothing is stored.
- The scores are computed anew on every load.
