# 0035: Sets of exercises tracked per side

- **Date:** 2026-12-08
- **Status:** Accepted
- **Extends:** [0026](0026-workout-templates.md) (template sets), [0031](0031-running-workouts-from-templates.md) (workout sets, prefill)

## Context

Exercises can be tracked per side (`unilateral`, [0006](0006-exercises-crud.md)), e.g. dumbbell curls per arm. Templates and workouts treated them like every other exercise: one row of values per set. Left and right often differ (e.g. 10 reps left, 9 right), so both should be tracked separately: as targets in the template and as logged values in the workout.

## Decision

- **Every side is its own set row.** Template and workout sets get the optional field `side` (`left`, `right`; open enum, [0015](0015-open-enums-in-the-spec.md)). A set of an exercise tracked per side is a left row followed by a right row, each with its own values. Rows without `side` count for both sides at once, as before. The server only checks that the value is known, not how rows are paired.
- **Set numbers:** the n-th row of a side belongs to set n. "3 sets" of a per-side exercise are six rows; card headers and the template summary count sets, not rows.
- **One rest per set, for both sides.** The rest after a set is stored on its last (right) row; the other rows of the set have none. In the template, only the last row of a set has a rest cell; the others show an empty space. In the workout, the rest line follows the last row of a set, and the rest timer starts once every row of the set is checked off, in any order.
- **Template form:** an exercise tracked per side is added with one empty left and one empty right row. "Add Set" copies the last row of every side. "Delete Set" removes the set with all its sides. The badge of a row shows the set number with "L" or "R" below it.
- **Running workout:** left and right are separate rows, each with its own values and check button. Only checked-off rows are saved, with their side.
- **Values of the last workout:** a row takes the values of the same set *and side* from the last time ([0031](0031-running-workouts-from-templates.md)). Rows without a match keep the template's values.
- **The rows decide, not the exercise.** Whether a template or workout is shown per side comes from the `side` of its rows. The exercise's `unilateral` flag is only read when the exercise is added to a template.
- **Storage:** new nullable column `side` in `workout_template_sets` and `workout_sets` (migration `0012`), limited to `left` and `right`.

## Consequences

- Existing templates and workouts keep their rows without side. A template whose exercise was already per side, or became per side later, keeps showing one row per set until the exercise is removed and added again.
- Turning off `unilateral` on an exercise doesn't change templates that already have left and right rows for it.
- The prompt when finishing a workout counts unchecked rows, so a missing side counts as one set.
- Older app versions ignore `side` and would drop it when they save a template again.
