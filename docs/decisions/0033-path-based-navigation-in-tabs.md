# 0033: Path-based navigation in tabs

- **Date:** 2026-12-08
- **Status:** Accepted. Superseded in parts by [0056](0056-tabs-keep-their-state.md) (one navigation path per tab, switching tabs keeps it)
- **Replaces:** [0032](0032-tapping-the-selected-tab-returns-to-its-main-view.md) (how the tab goes back to its main view)

## Context

With [0032](0032-tapping-the-selected-tab-returns-to-its-main-view.md), tapping the selected tab created its page anew: the way back to the main view was not animated, and a page already at its main view started over too. In Apple's apps the pushed pages slide back, as with the back button ([0018](0018-follow-apple-interaction-patterns.md)).

## Decision

- **One navigation path for the selected tab.** `ContentView` owns a `TabNavigation` with a `NavigationPath` and passes it down in the environment. A tab's page wraps its content in `TabNavigationStack`, a `NavigationStack` bound to that path.
- **Tapping the selected tab again** empties the path: the pushed pages slide back to the main view. On the main view it does nothing. Switching to another tab empties the path as before, so every tab opens at its main view.
- **Pages push values, not views.** `NavigationLink(value:)` or `navigation.path.append(...)`; never `NavigationLink { Destination() }` or `navigationDestination(isPresented:)`, because those pages are not in the path and would not go back. Records are pushed as themselves (`ExerciseRecord`, `WorkoutTemplateRecord`); pages without a record get a small route type (`ExerciseListRoute`, `WorkoutTemplateListRoute`).
- **Each feature registers its own destinations** in one modifier (`exerciseDestinations()`, `workoutTemplateDestinations()`), applied to the root of the tab's stack (Training page). A new feature adds its own modifier.
- Sheets (forms, pickers) keep their own `NavigationStack`; they are not part of the tab's path.
- The rule of [0028](0028-no-query-predicates-in-navigation-destinations.md) still applies: pushed pages are created anew with updates of the root and don't use `@Query` predicates.

## Consequences

- Going back is animated like in Apple's apps, and the main view keeps its scroll position.
- Tapping the selected tab on its main view doesn't scroll to the top (Apple's apps do); not built.
- A page that wants to push something must have a value and a registered destination for it.
