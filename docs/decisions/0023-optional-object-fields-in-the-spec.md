# 0023: Optional object fields in the OpenAPI spec

- **Date:** 2026-12-08
- **Status:** Accepted

## Context

utoipa declares an `Option<T>` field whose type is another schema as `oneOf: [$ref T, {type: null}]`. The Swift OpenAPI generator leaves such properties out of the generated type without an error. The sync types (`FeedItem.exercise`, `PushChange.exercise`, `PushResult.exercise`, `PushResult.error`) were missing in the app because of this.

## Decision

- An optional field whose type is another schema is annotated with `#[schema(nullable = false)]`. The spec then declares it as a plain `$ref` that is not in `required`: the field may be missing, but it is never `null`.
- In responses the field is left out instead of being sent as `null` (`#[serde(skip_serializing_if = "Option::is_none")]`), so the spec matches what the server sends.
- In requests the server still accepts `null` as well as a missing field.
- Optional fields of plain types (`String`, `Uuid`, dates, numbers) stay as they are: `type: [<type>, "null"]` works in the generator.

## Consequences

- The generated Swift types have the optional object fields as plain optionals.
- A new optional object field needs the annotation; without it, the field is silently missing in the app. A look at the generated Swift type after changing the spec shows it.
