# 0073: Smaller numbers on the Today page

- **Date:** 2026-12-12
- **Status:** Accepted
- **Changes:** [0060](0060-typography-and-borderless-cards.md)

## Context

The numbers on the Today page were too large.

## Decision

The numbers move down one step on the type scale. The scale itself stays as it is.

| Number | Before | Now |
|---|---|---|
| Ring values | `displayMedium` (26) | `displaySmall` (20) |
| Highest, lowest and average stress | `displayLarge` (36) | `displayMedium` (26) |
| Stress gauge | `displayLarge` (36) | `displayMedium` (26) |
| Vital values | `displayMedium` (26) | `displaySmall` (20) |

## Consequences

- The ring tiles and the stress gauge are shared components, so the macro rings on the Nutrition page and the gauge on the Stress page are smaller too.
