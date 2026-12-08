# 0028: No `@Query` predicates in pages opened by a NavigationLink

- **Date:** 2026-12-08
- **Status:** Accepted

## Context

Opening a workout template from the template list froze the app at 100 % CPU. The template detail page had `@Query(filter: ExerciseRecord.visible)`. A `NavigationLink { Destination() }` creates its destination anew with every update of the list. Predicates can't be compared, so every new `@Query` fetched again, which updated the list, which created the destination again, without end.

## Decision

- A page that is the destination of a `NavigationLink` doesn't use `@Query` with a `filter` predicate. It queries without a predicate (sorting is fine) and filters in code.
- The template detail page queries all exercises; `ExerciseLookup` leaves out exercises deleted on this device, so they still show as "Deleted Exercise".
- Root pages and pages in sheets may keep using predicates (they aren't recreated by a parent list).

## Consequences

- The filter runs in memory instead of in the store. That is fine for the number of records a user has.
- New pushed pages follow this rule; the comment on the detail page's `@Query` points here.
- The exercise list and the template list are pushed from the Training page and still use predicates. They showed no loop (the loop was only seen with a pushed page below a `List` of records), so they were left as they are. If they ever freeze, this rule is the fix.
