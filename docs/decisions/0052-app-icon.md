# 0052: App icon

- **Date:** 2026-12-09
- **Status:** Accepted

## Context

The app had no icon; the asset catalog only had an empty `AppIcon` slot.

## Decision

- The icon shows "101" in Inter Display ExtraBold, centered, in the colors of the Graphite theme ([0040](0040-graphite-theme.md)).
- One 1024 × 1024 px image per appearance; Xcode creates the other sizes:
  - `AppIcon.png` (default): white background, "101" in `#0E0E10`.
  - `AppIcon-Dark.png` (dark): `#0E0E10` background, "101" in white.
  - `AppIcon-Tinted.png` (tinted): grayscale, iOS adds the tint.
- The images have no transparency and no rounded corners; iOS rounds them.

## Consequences

- Changing the icon means replacing the three PNGs in `ios/Gym101/Assets.xcassets/AppIcon.appiconset`.
- The vector sources are not in the repository.
