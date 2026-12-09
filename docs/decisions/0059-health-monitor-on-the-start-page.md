# 0059: Health monitor on the start page

- **Date:** 2026-12-10
- **Status:** Accepted
- **Builds on:** [0039](0039-start-page-with-recovery-strain-and-sleep.md) (start page), [0058](0058-today-switches-after-waking-up.md) (which day Today shows)

## Context

The start page should show a health monitor like the one in the Bevel app: respiratory rate, resting heart rate, heart rate variability, blood oxygen, wrist temperature, and sleep, each with its value and whether it is normal.

## Decision

- **Placement:** a "Health Monitor" section below "Stress and Energy", with six cards in two columns. The cards open nothing.
- **Day:** the day Today shows ([0058](0058-today-switches-after-waking-up.md)).
- **Values:**
  - Respiratory rate, heart rate variability (SDNN), blood oxygen: mean while asleep, or from 20:00 to 8:00 without sleep data.
  - Resting heart rate: the mean Apple Health recorded on the day.
  - Wrist temperature: Apple Watch's sleeping wrist temperature in the night window (18:00 to 18:00), in °C.
  - Sleep: time asleep.
- **Normal range:** the user's own mean ± 2 standard deviations of the daily values of the 30 days before. It needs at least 4 days with a value; before that the card says "No range yet". Without a value it says "No data".
- **Status:** "Normal" in green, "Low" or "High" in yellow. The status says where the value lies, not whether that is good or bad.
- **Apple Health:** the app additionally reads respiratory rate, blood oxygen, and sleeping wrist temperature ([0038](0038-reading-apple-health-in-the-app.md)).

## Consequences

- All values except sleep from an iPhone need an Apple Watch worn at night.
- Apple Health asks for access to the three new types on the next launch.
- The ranges are this app's own formula, not medical reference values.
