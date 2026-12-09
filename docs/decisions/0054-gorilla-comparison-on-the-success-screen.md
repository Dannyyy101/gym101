# 0054: Gorilla comparison on the success screen

- **Date:** 2026-12-09
- **Status:** Accepted

## Context

The success screen after a workout ([0049](0049-workout-success-screen.md)) shows the volume in kilograms. A fun comparison ("You lifted 14 gorillas") makes the number easier to feel. Achievements may follow later.

## Decision

- **Where:** only on the success screen, as a card below time, sets and volume: a picture of a gorilla, "You lifted 14 gorillas" and "A gorilla weighs about 160 kg."
- **Only a gorilla for now.** An adult male gorilla counts as 160 kg. The object is a `LiftedObject` (name, weight, image), so more objects can be added later without changing the card.
- **Number:** volume ÷ 160, with one decimal below 10 and whole numbers from 10 on. "1 gorilla" is singular. Below 0.1 gorillas (under 16 kg, e.g. workouts without weights) the card is not shown.
- **Picture:** the illustration supplied by the user, with its grey background removed (macOS Vision foreground mask) so it works in light and dark mode ([0053](0053-light-appearance.md)). It is stored as the asset `Gorilla`, 701 × 720 px.

## Consequences

- The feed ([0051](0051-workout-feed-with-likes-and-reactions.md)) does not show the comparison.
- Every further object needs its own picture in the same style.
