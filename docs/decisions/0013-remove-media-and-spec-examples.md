# 0013: Remove exercise media, add example values to the spec

- **Date:** 2026-12-08
- **Status:** Accepted
- **Supersedes:** the `image_url` and `video_url` fields of [0009](0009-exercise-tracking-equipment-creator-media.md)

## Context

[0009](0009-exercise-tracking-equipment-creator-media.md) added `image_url` and `video_url` to exercises. One image and one video per exercise would likely not last, so by CLAUDE.md rule 4 they shouldn't exist yet.

The Bruno requests generated from the spec filled bodies and path parameters with placeholders (empty id, empty name, intensity 0), so every request except the lists failed.

## Decision

- `image_url` and `video_url` are removed (migration `0004_remove_exercise_media.sql`). Media will be designed when it is needed. `instructions` stays.
- Request bodies and path parameters have `example` values in the spec (`#[schema(example = ...)]`, `example = ...` in `params`), so the generated Bruno requests work without editing:
  - The example exercise is a "Bench Press" with id `3fa85f64-5717-4562-b3fc-2c963f66afa6`, in the category "Strength training".
  - Path parameters use the same id, so Create, Get, Update, and Delete work on the same exercise.

## Consequences

- Every new endpoint needs example values for its request body and path parameters (CLAUDE.md rule 6).
- The example "Create exercise" request works once per database. After that the id exists (deleted exercises keep their id) and the request returns `409`, until the id in the request is changed.
