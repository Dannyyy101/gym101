# 0056: Tabs keep their state

- **Date:** 2026-12-09
- **Status:** Accepted
- **Replaces:** parts of [0033](0033-path-based-navigation-in-tabs.md) (one navigation path for the selected tab, switching tabs empties it)

## Context

`ContentView` only rendered the selected tab's page. Switching tabs threw the page away with its `@State`: coming back, the Today page started empty and read Apple Health again, the feed loaded its first page again, and the scroll position was lost. In Apple's apps, every tab stays as the user left it ([0018](0018-follow-apple-interaction-patterns.md)).

## Decision

- **Pages stay once opened.** `TabPages` creates a tab's page the first time the tab is selected and keeps it. Pages of other tabs stay in the view hierarchy, invisible, not tappable, and hidden from VoiceOver. Tabs never opened aren't created, so they don't load anything at launch.
- **One navigation path per tab.** `TabNavigations` holds a `TabNavigation` for every tab; each page gets its own in the environment. Everything else of [0033](0033-path-based-navigation-in-tabs.md) stays (pages push values, `TabNavigationStack`, destinations per feature).
- **Switching tabs keeps the path.** A tab opens where the user left it, with pushed pages still open. Tapping the selected tab again still empties its path and goes back to its main view.
- **Notifications open the main view.** A notification route empties the path of its tab before selecting it, as before.

## Consequences

- Pages load when first opened and then on their own triggers (pull to refresh; the Today page also when the app becomes active), no longer with every tab switch. New feed posts show after pulling to refresh.
- Opened pages stay in memory and keep observing their data while hidden.
