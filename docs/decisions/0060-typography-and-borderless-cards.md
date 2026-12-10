# 0060: Typography and borderless cards

- **Date:** 2026-12-10
- **Status:** Accepted
- **Extends:** [0040](0040-graphite-theme.md), [0052](0052-app-icon.md), [0053](0053-light-appearance.md)

## Context

The app icon ([0052](0052-app-icon.md)) works well: "101" in a very heavy, tightly set display typeface, plain black and white, one flat surface, and a lot of empty space. The rest of the app didn't match it yet:

- The app used only the system font, with about 30 font sizes set one by one in the views and no type scale. The icon's typeface was not used anywhere.
- Almost everything sat in a card or capsule with a fill and a 1 pt border, which looked busier and softer than the flat icon.
- Key values such as scores and workout totals were about the same size as the text around them.

## Decision

- **Inter Display ExtraBold for numbers and titles.** The typeface of the icon is bundled as `ios/Gym101/DesignSystem/Fonts/InterDisplay-ExtraBold.ttf` (SIL Open Font License, license file next to it) and registered under `UIAppFonts` in `Gym101-Info.plist`. Large navigation titles use it at 34 pt. Running text and SF Symbols stay in the system font.
- **One type scale in `AppFont`.** All views take their fonts from `AppFont` ([AppFont.swift](../../ios/Gym101/DesignSystem/AppFont.swift)) and never use literal sizes, like the colors in `AppColor` ([0040](0040-graphite-theme.md)):

  | Token | Font | Size | Used for |
  |---|---|---|---|
  | `hero` | Inter Display ExtraBold | 56 | the one main number of a page |
  | `displayLarge` | Inter Display ExtraBold | 36 | large values, screen titles |
  | `displayMedium` | Inter Display ExtraBold | 26 | values on cards, section titles |
  | `displaySmall` | Inter Display ExtraBold | 20 | small values, card titles |
  | `headline` | system semibold | 17 | row titles |
  | `body` / `bodyStrong` | system regular / semibold | 15 | running text, buttons |
  | `subheadline` / `subheadlineStrong` | system regular / semibold | 13 | secondary lines |
  | `caption` / `captionStrong` | system regular / semibold | 12 | notes, units, times |
  | `caption2` / `caption2Strong` | system regular / semibold | 11 | axis labels, section labels, tabs |
  | `iconSmall` … `iconHero` | system | 15, 17, 20, 28, 64 | SF Symbols |

  The former sizes 14 and 10 are merged into 13 and 11, and medium and bold text weights into semibold.
- **Bigger key numbers.** The score on the Recovery, Strain and Sleep pages uses `hero` in a 200 pt ring (was 40 pt in 180 pt). The Today rings are 100 pt with `displayMedium` values (was 84 pt and 18 pt). Workout totals, the workout timer, and the values on health and nutrition cards use the display sizes.
- **No borders.** Cards, list rows, round buttons, profile pictures, pills, chips, and search fields have only a fill, no outline. Outlines stay only where they mean something: the focused set field, the selected body part, today in the calendar, and the dashed "add" placeholders.
- **More space between cards.** The cards of a page are 20 pt apart (was 14 pt), like on the Today page.

## Consequences

- Changing the typography of the app means changing the values in `AppFont`. Every new text style needs a token there.
- Cards are told apart from the background only by their fill. In light mode that is `#F4F4F5` on `#FFFFFF`, a low contrast ([0053](0053-light-appearance.md)).
- The app bundles one font file (about 420 KB).
