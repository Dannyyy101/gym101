# 0009: Exercise tracking type, equipment, creator, instructions, and media

- **Date:** 2026-12-08
- **Status:** Accepted, `image_url` and `video_url` removed by [0013](0013-remove-media-and-spec-examples.md)

## Context

Exercises need to say what is logged per set and which equipment is used. The same movement with different equipment (e.g. lat pulldown on the cable and on the machine) is a different exercise. Exercises should also have a creator, and room for instructions and media.

## Decision

- **`tracking_type`** (required enum): `weight_reps`, `reps`, `time`, `distance`. The app shows it as a dropdown.
- **`equipment`** (required enum, one per exercise): `barbell`, `dumbbell`, `cable`, `machine`, `bodyweight`, `kettlebell`, `band`, `other`. The app shows it as a dropdown.
- **Names are not unique.** Two exercises may have the same name, e.g. "Lat Pulldown" with `cable` and with `machine`.
- **`creator_id`** (UUID, nullable, read-only): always `null` until user accounts exist. No foreign key yet, because there is no users table.
- **`instructions`**, **`image_url`**, **`video_url`** (text, nullable, optional in requests): not used yet. They exist so the API doesn't need a change once they are.
- Exercises that existed before migration `0003` got `weight_reps` and `other`.

## Consequences

- In the app, `tracking_type` and `equipment` are enums with an unknown fallback case (see [0001](0001-backend-and-sync.md)), so new values don't break old app versions.
- Lists of exercises are ordered by name and then by id, so exercises with the same name still have a stable order.
