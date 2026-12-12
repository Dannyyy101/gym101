# 0079: Neck as a body part

- **Date:** 2026-12-12
- **Status:** Accepted

## Context

Exercises such as chin tucks work the neck, which was not one of the body parts of [0006](0006-exercises-crud.md).

## Decision

`neck` is a body part, shown as "Neck" in the app and drawn on both figures of the body map.

## Consequences

- App versions without it show "Unknown" and leave the neck off the body map (open enum, [0015](0015-open-enums-in-the-spec.md)).
- A backend without it fails to read exercises that use it. Data with `neck` may only be written to an environment after its backend is deployed.
