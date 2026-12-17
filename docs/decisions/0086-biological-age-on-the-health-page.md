# 0086: Biological age on the Health page

- **Date:** 2026-12-17
- **Status:** Accepted
- **Builds on:** [0038](0038-reading-apple-health-in-the-app.md) (reading Apple Health), [0039](0039-start-page-with-recovery-strain-and-sleep.md) (nights), [0080](0080-weight-tracking-in-apple-health.md) (body weight)

## Context

The "Runs" tab was an empty placeholder, and runs now live in Training ([0081](0081-training-sports-and-shared-calendar.md)). A Health tab should take its place ([#75](https://github.com/Dannyyy101/gym101/issues/75)), hold the body weight, and show the user's biological age ([#84](https://github.com/Dannyyy101/gym101/issues/84)). Apple published how its Health Age works: [Development of Health Age](https://www.apple.com/newsroom/pdfs/Learn%20more%20about%20our%20clinically%20backed%20Health%20Age%20study%20(PDF).pdf) (December 2026).

## Decision

- **Health tab instead of Runs.** Same place and icon in the tab bar. The page shows the biological age, then the "Body" section with the weight, which moves here from the Today page.
- **Formula.** Biological age = age + the sum of one gap in years per value. A gap grows linearly from 0 at the neutral value to a limit on each side, and stays the same beyond it.

  | Value | Neutral | Younger up to | Older up to | Source |
  |---|---|---|---|---|
  | VO2 max | median for age and sex | −4 (+13 ml/kg/min) | +4 (−13) | Apple |
  | Resting heart rate | median for age and sex | −1 (−10 bpm) | +3 (+16) | Apple |
  | Steps per day | 6,000 | −1.5 (13,000) | +4 (2,000) | Apple |
  | Exercise minutes per day | 20 | −2 (90) | +2 (5) | Apple |
  | Overnight HRV (SDNN), optional | median for age and sex | −1 (+20 ms) | +2 (−9) | Apple |
  | Sleep regularity index, optional | 81 | −1 (86.3) | +1.7 (73.8) | own |
  | Hours asleep, optional | 7 | −0.5 (7.5) | +0.8 (6) | own |
  | Strength training per week, optional | 0 min | −1 (40 min) | – | own |

- **Required and optional.** Without VO2 max, resting heart rate, steps, exercise minutes, or a date of birth, there is no result; the card lists what is missing. Missing optional values count 0. There is no result under 18, because the medians are for adults.
- **Medians.** Apple prints them only as curves (figure S1). The curves are vector graphics, so the medians at the ages 20, 25, …, 80 were computed from their coordinates. Ages in between lie on the line between two of them. Without a sex in Apple Health, the mean of both medians counts, as Apple does it.
- **Sleep.** Other apps can't read Apple's Sleep Score. Sleep together has Apple's range (−1.5 to +2.5), about two thirds of it for regularity, which predicted mortality better than duration in the UK Biobank ([Windred et al. 2024](https://pmc.ncbi.nlm.nih.gov/articles/PMC10782501/)).
  - Regularity is the sleep regularity index: how likely the user is in the same state, asleep or awake, at the same time on two days in a row. 81 is the study's median, 73.8 and 86.3 are its quartiles.
  - The limits for the hours are roughly the study's lowest and highest fifth.
- **Strength training** is the time of the workouts finished in gym101, not of strength workouts from other apps.
- **Time window.** Means over the last 60 full days, with at least 7 days that have a value. VO2 max: mean of the last 30 days, at least one value. Sleep needs 7 nights that follow another recorded night.
- **Days without exercise.** Apple Health has no value for them. A day with a resting heart rate, which only a worn watch records, therefore counts as 0 minutes.
- **On the device.** It is computed when the page appears, when the app becomes active, and on pull to refresh. Nothing is stored or uploaded.
- **Apple Health** additionally asks for the biological sex.

## Consequences

- The tab needs an Apple Watch: VO2 max, resting heart rate, and exercise minutes come from it.
- It is an approximation. Apple's own curves are not straight lines, and Apple also uses blood values, so the result differs from Apple's Health Age. It is not a medical value.
- VO2 max, resting heart rate, and exercise depend on each other. Their gaps are simply added, as Apple does it.
- Sleeping much longer than 7.5 hours is not counted as worse.
- Apple turns its Health Age off during pregnancy and adapts it for wheelchair users. gym101 does neither yet.
- Apple Health asks for access again on the next launch because of the biological sex.
