# 0053: Light appearance

- **Date:** 2026-12-09
- **Status:** Accepted
- **Replaces parts of:** [0040](0040-graphite-theme.md) ("Dark only")

## Context

The light app icon ([0052](0052-app-icon.md)), white with "101" in near-black, should also be available as a look for the whole app. Until now the app forced dark mode.

## Decision

- **Follows the system.** The app uses the system appearance (Settings → Display & Brightness), like Apple's apps ([0018](0018-follow-apple-interaction-patterns.md)). There is no switch inside the app. `.preferredColorScheme(.dark)` is removed from the app; previews stay dark.
- **Graphite light.** Every color in `AppColor` has a light and a dark value; the dark values are unchanged:

  | Color | Light | Dark |
  |---|---|---|
  | background | `#FFFFFF` | `#0E0E10` |
  | surface | `#F4F4F5` | `#1E1E21` |
  | line | `#E4E4E7` | `#303034` |
  | text | `#0E0E10` | `#FFFFFF` |
  | textMuted | `#6E6E73` | `#8E8E93` |
  | accent | `#0E0E10` | `#FFFFFF` |
  | accentSecondary | `#9A9AA0` | `#9A9AA0` |
  | onAccent | `#FFFFFF` | `#0E0E10` |

- **Unchanged:** the system colors for recovery, macronutrients and destructive actions, which adapt on their own.
- Views keep taking all colors from `AppColor` ([0040](0040-graphite-theme.md)).

## Consequences

- Users with the system in light mode now see the app in white.
- Every new color in `AppColor` needs a light and a dark value.
