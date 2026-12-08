# 0015: Open enums in the OpenAPI spec

- **Date:** 2026-12-08
- **Status:** Accepted

## Context

[0001](0001-backend-and-sync.md) requires that every enum has an unknown fallback, so a new server value doesn't break older apps. The Swift OpenAPI generator turns a plain `enum` schema into a closed Swift enum, and decoding fails as soon as the server sends a value the app doesn't know.

## Decision

- Enum fields in responses and requests are declared in the spec as `anyOf: [$ref <Enum>, string]` via `crate::openapi::open_enum::<T>()`. The enum schemas themselves are still listed under `components.schemas`, so the known values stay documented.
- In Swift this generates a payload with `value1` (the known enum) and `value2` (the raw string). The app stores and sends the raw string, so unknown values survive a sync unchanged, and it shows unknown values as "Unknown".
- The server still only accepts known values and answers unknown ones with `422`.

## Consequences

- Adding an enum value on the server is not a breaking change for existing app versions.
- The generated Swift types are a bit less convenient (`value1`/`value2` instead of a plain enum). The app wraps this in small typealiases and display helpers.
