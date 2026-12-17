# 0087: Ask for Apple Health access only at launch

- **Date:** 2026-12-17
- **Status:** Accepted
- **Replaces parts of:** [0080](0080-weight-tracking-in-apple-health.md) (write access is requested when the user adds a weight for the first time)
- **Extends:** [0038](0038-reading-apple-health-in-the-app.md) (read access is requested on launch)

## Context

The app asked for read access at launch and for write access to body mass in the middle of adding a weight. The second dialog interrupted the user, and afterwards the weights of other apps were missing until the app was restarted and had asked for read access again ([#88](https://github.com/Dannyyy101/gym101/issues/88)).

## Decision

- **One request at launch.** `HealthStore.requestAccess()` asks for all read and write access together. HealthKit only shows its sheet for access it hasn't asked about yet: on the first launch, and on the first launch after an update that adds a type.
- **Never in the middle of the app.** No page or action opens the Apple Health dialog. `requestWriteAccess(to:)` is removed.
- **One list of written types.** `HealthDataType.written` lists every type the app writes, like `HealthDataType.all` does for the types it reads. A new type is one more entry.

## Consequences

- Users are asked for write access to their weight even if they never log one.
- If write access was denied, adding a weight fails and the sheet says where to allow it, as before.
- The watch app is unchanged: it still asks when the first training starts there ([0061](0061-apple-watch-trainings.md)).
