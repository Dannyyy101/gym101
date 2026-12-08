# 0032: Tapping the selected tab returns to its main view

- **Date:** 2026-12-08
- **Status:** Replaced by [0033](0033-path-based-navigation-in-tabs.md)

## Context

After navigating into a tab (e.g. Training → template detail), tapping the tab's icon in the tab bar did nothing. In Apple's apps, tapping the selected tab again goes back to the tab's main view ([0018](0018-follow-apple-interaction-patterns.md)).

## Decision

- `AppTabBar` tells `ContentView` when the selected tab is tapped again (`onReselect`). Switching to another tab works as before.
- `ContentView` then creates the tab's page anew (it changes the page's `id`), so its navigation stack starts at the main view.

## Consequences

- Works for every tab, including later ones, without code in the pages.
- Unlike in Apple's apps, the way back is not animated, and a page that is already at its main view also starts over (scrolled to the top, local state such as a search text reset). An animated pop would need value-based navigation (`NavigationStack(path:)`) in every tab instead of `NavigationLink(destination:)`.
