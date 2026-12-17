# 0031: Running workouts started from templates

- **Date:** 2026-12-08
- **Status:** Accepted, sets per side added in [0035](0035-sets-per-side.md), minimizing in [0066](0066-minimize-running-workout.md), green completion in [0067](0067-green-completed-sets-and-exercises.md), adding exercises and updating the template in [0084](0084-edit-running-workouts-and-update-the-template.md)
- **Replaces parts of:** [0029](0029-template-pages-with-set-tables.md) ("Start" was not built)

## Context

Templates ([0026](0026-workout-templates.md)) should be started as a running workout. A started workout should always hold the values of the last workout. For that, finished workouts have to be stored, and like everything else they must work offline and reach all devices ([0021](0021-sync-core-for-all-data-types.md)).

## Decision

- **Workouts are a synced data type.** Entity type `workout`, sync scope `user`, private to their creator like templates. Fields: `id` (client UUID), `template_id` (optional, not checked, may point to a deleted template), `name` (required, not blank; the template's name), `started_at`, `ended_at` (not before `started_at`), and `exercises`: ordered `{ exercise_id, sets }` with at least one set each; a set has the optional values `reps`, `weight_kg`, `duration_seconds`, `distance_meters`, none negative. Exercise ids are not checked, for the same reason as in templates.
- **Only finished workouts are synced.** The running workout is a separate local record (`ActiveWorkoutRecord`, at most one per device) holding the prefilled values, the rest time per set, which sets are checked off, and the rest timer. Finishing turns it into a `WorkoutRecord` with a pending create, which the sync pushes.
- **Storage and API:** `workouts`, `workout_exercises`, `workout_sets` (keyed like the template tables, deleted with their workout). The feed, push, and push result carry the new optional field `workout`. REST endpoints for Bruno and tools: `POST /workouts`, `GET /workouts` (paginated, newest `started_at` first), `GET`, `PUT`, `DELETE /workouts/{id}`.
- **Values of the last workout:** every exercise is prefilled from the most recent finished workout (by `started_at`) that contains the exercise, from whatever template. Set *n* takes the reps, weight, duration, and distance of set *n* of that time. The number of sets and the rest times come from the template; sets the last time didn't have keep the template's values. If an exercise appears more than once in that workout, its first entry counts. The search reads the workouts on the device newest first, in batches, and stops once every exercise is found.
- **Starting:** "Start Workout" on the template detail page, disabled for a template without exercises. A second workout can't be started while one is running.
- **Running workout screen:** shown as a sheet over the app whenever a workout is running, also after a restart. It can't be swiped away; only "Finish" or "⋯ → Discard Workout" (asks first) close it. Top: time since the start, the workout's name, "Finish", and "⋯". Then every exercise as a card: set number, an editable cell per value of the tracking type, and a check button; between the sets a line with the rest time; "Add Set" at the bottom copies the last set.
- **Rest timer:** checking off a set with a rest time starts a countdown, shown in a bar at the bottom with the exercise's name and "Skip". It hides itself when the time is up. Checking off another set restarts it.
- **Finishing:** only checked-off sets are saved; exercises without one are left out. If every set is checked off, "Finish" saves right away. If some aren't, it asks first ("N sets aren't checked off and won't be saved."). If none is, it only offers "Discard Workout".

## Consequences

- The app reads the feed again from the start once after the update, because it knows a new entity type ([0021](0021-sync-core-for-all-data-types.md)).
- Templates keep their own values; they are not changed by workouts.
- There is no list of past workouts and no way to edit or delete one in the app yet. The model and the sync already support it.
- The rest timer has no sound, vibration, or notification when it ends, also not in the background.
- A running workout lives on one device only and is lost if the app is deleted before finishing.
