# 0040: Graphite theme

- **Date:** 2026-12-09
- **Status:** Accepted, "Dark only" replaced by [0053](0053-light-appearance.md)
- **Supersedes:** the "Glut" color palette named in [0017](0017-exercise-pages-and-body-map.md), [0018](0018-follow-apple-interaction-patterns.md), and [0029](0029-template-pages-with-set-tables.md)

## Context

Issue #55 asks for a new look based on a reference image (neutral near-black screen, slightly lighter rounded cards, white text and white accents) and for the app design to be easy to change. For now only dark mode is needed.

## Decision

- **Palette:** the theme is called "Graphite". Background `#0E0E10`, surface `#1E1E21`, line `#303034`, text `#FFFFFF`, muted text `#8E8E93`, accent `#FFFFFF`, secondary accent `#9A9AA0`, text on accent `#0E0E10`.
- **Single place:** all views take their colors from `AppColor` ([AppColor.swift](../../ios/Gym101/DesignSystem/AppColor.swift)) and never use literal colors. Changing the look of the app means changing the values there.
- **Dark only:** the app keeps `.preferredColorScheme(.dark)`. No light palette is added for now.
- **Unchanged:** the traffic-light colors for recovery and the red for destructive actions stay the system colors, so they keep their meaning.

## Consequences

- Rings, tabs, buttons, and selections are now white or grey instead of orange and amber. Strain and sleep are told apart by white versus grey.
- A later redesign only needs new values in `AppColor`.
