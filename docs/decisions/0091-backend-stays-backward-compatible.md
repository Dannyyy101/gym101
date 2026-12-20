# 0091: The backend stays backward compatible

- **Date:** 2026-12-20
- **Status:** Accepted
- **Extends:** [0001](0001-backend-and-sync.md) and [0002](0002-rust-backend.md) (compatibility rules)

## Context

[0001](0001-backend-and-sync.md) set compatibility rules for the API, but they were only meant to apply "from the first app release" ([0007](0007-categories-table.md), [0010](0010-pagination.md) broke them on purpose while no app used the API). Now app versions are installed on phones that don't update right away, so older apps talk to the current Rust backend ([#96](https://github.com/Dannyyy101/gym101/issues/96)).

## Decision

- **Every backend change keeps working for every released app version.** There are no exceptions like in 0007 and 0010 anymore.
- **The rules of [0001](0001-backend-and-sync.md) are binding**:
  - Only additive API changes: new request fields are optional or have a default, new response fields are optional. Never rename or remove an endpoint or field, change its type, or make an optional field required.
  - New enum values only in open enums ([0015](0015-open-enums-in-the-spec.md)).
  - New optional object fields follow [0023](0023-optional-object-fields-in-the-spec.md).
  - New sync record types are new `entity_type`s; older apps skip them ([0021](0021-sync-core-for-all-data-types.md)).
  - Unavoidable breaking changes get a new endpoint version (`/v2/...`); the old one stays as long as an app version uses it.
  - Database migrations follow expand/contract: add the new, migrate the data, remove the old only when nothing reads it anymore.
- **Behavior counts too, not only the spec.** An endpoint keeps doing what older apps rely on: the same validation, the same meaning of fields, and the same visibility of data. A new feature that older apps can't show must still leave them with something that makes sense (like a run in the feed of an older app, [0082](0082-post-runs-rides-and-swims-to-the-feed.md)).
- **Every decision that changes the API says how older apps behave** with the change.

## Consequences

- New features take more care: data has to make sense to apps that don't know the feature.
- Old fields and endpoints can pile up, because nothing can be removed while an app uses it.
- [0002](0002-rust-backend.md) plans an `oasdiff breaking` check in CI, but `ci.yaml` doesn't run it yet, so breaking spec changes are not caught automatically.
- There is no minimum app version check, so the backend can't tell an app is too old, and it can't ask it to update. Until there is one, "as long as an app version uses it" means: for good.
