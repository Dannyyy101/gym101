# 0025: The app only offers deleting what the user may delete

- **Date:** 2026-12-08
- **Status:** Accepted

## Context

Only the creator of an exercise may delete it ([0024](0024-shared-exercises.md)). The app offered "Delete" for every exercise; the server refused it for exercises of others and the exercise came back after the sync. Deleting someone else's exercise should not be possible in the app at all. To tell its own exercises apart, the app needs its user id in the API: `creator_id` is that id, not the Zitadel user id the app knows from sign-in.

## Decision

- **`GET /me`** returns the signed-in user (`{ id }`), the id the API uses for that user.
- The app fetches it once, as the first step of a sync while it is unknown, and stores it with the local account (`LocalAccount.serverUserID`). Signing out deletes it with the rest of the local data.
- The app offers "Delete" (swipe in the list, button in the edit sheet) only for exercises the user created: `creator_id` equals the stored id, or the exercise was created on this device and isn't on the server yet. While the id is unknown, only the latter can be deleted.
- The server keeps refusing deletes by others (`403`, push result `forbidden`) for clients that don't check, e.g. older app versions, Bruno, or a change of the creator between two syncs.

## Consequences

- One extra request in the first sync after sign-in (or after updating the app), none afterwards.
- Other permission rules for later data types use the same stored id.
