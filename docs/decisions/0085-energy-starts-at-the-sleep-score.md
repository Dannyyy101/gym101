# 0085: Energy starts at the sleep score and stress uses it up

- **Date:** 2026-12-17
- **Status:** Accepted
- **Changes:** [0044](0044-stress-and-energy-on-the-start-page.md) (energy, and the heart rate variability part of the stress)

## Context

After a completely normal night the energy was only about 60 %. It started at the recovery score, which compares the body to its own average: heart rate variability and resting heart rate at the 30-day average give 50 of 100 points, so 8 hours of sleep started the day at 65 %. Stress didn't use up energy, and strain between midnight and falling asleep lowered the energy of the next morning. In the stress, one heart rate variability reading counted for half of the score until the next one, often for hours.

## Decision

- **Energy after waking up:** the sleep score of the main sleep plus 0.5 × (body score − 50), within 0–100. The body score is the mean of the recovery's heart rate variability and resting heart rate parts with their weights there (0.5 and 0.2), so it is 50 at the average. Without recovery it is the sleep score, without a recorded night the recovery score.
- **Energy used:** only what happens after waking up counts.
  - Stress: 8 points per hour × stress / 100. Each reading counts until the next one, at most 15 minutes. Readings during workouts are left out, because strain counts their effort.
  - Strain: 50 × the share of the highest strain, computed from the heart rates since waking up.
- **Main sleep:** the longest sleep of the night. Sleep after less than 3 hours awake continues the same sleep; after a longer time it is a separate one, such as a nap.
- **Waking up** is the end of the main sleep. Without sleep data it is 8:00.
- **Stress:** the heart rate variability part moves evenly from the score of the latest reading to its neutral value (50) over 4 hours.
- The recovery score is unchanged.

## Consequences

- A normal 8-hour night starts the day at about 95–100 %. A 16-hour day with an average stress of 35 uses about 45 points, before strain.
- Energy and recovery can differ a lot: recovery compares the body to its average, energy shows what is left of the day.
- Time without heart rates (watch not worn) uses no energy.
- A nap adds no energy; it only uses little, because stress is low while asleep. The sleep score itself still includes naps.
- The energy and stress of past days change too, because nothing is stored.
