# 0082: Posting runs, rides and swims to the Feed

- **Date:** 2026-12-13
- **Status:** Accepted
- **Extends:** [0051](0051-workout-feed-with-likes-and-reactions.md) (the feed also shows runs, rides and swims), [0081](0081-training-sports-and-shared-calendar.md)
- **Replaces parts of:** [0021](0021-sync-core-for-all-data-types.md) and [0038](0038-reading-apple-health-in-the-app.md) ("Apple Health is not part of the sync", "health data stays on the device": finished runs, rides and swims are uploaded as workouts)

## Context

Runs, rides and swims recorded with Apple's Workout app show on the Training page ([0081](0081-training-sports-and-shared-calendar.md)), but only on the device. Once finished, they should be posted to the Feed like strength workouts, so friends can like them and react to them (issue #74).

## Decision

- **A run, ride or swim is a workout with an endurance part.** `WorkoutFields` gets an optional `endurance` object: `sport` (open enum `running`, `cycling`, `swimming`), `location` (open enum `indoor`, `outdoor`, `pool`, `open_water`, optional), `duration_seconds` (the time without pauses, at most from start to end) and `distance_meters` (optional). Such a workout has no exercises. It is stored in `workouts` (four nullable columns), so the feed, likes and reactions work for it without any change, and its id is the UUID of the workout in Apple Health.
- **No new endpoints.** The app posts with `POST /workouts` and removes with `DELETE /workouts/{id}`. The change is additive: an older app shows such a post as a workout named "Outdoor Run" without sets.
- **They are workouts of the sync too.** Writing them records a change like every workout, so the id checks of the sync protect them. The app doesn't store pulled workouts that have an endurance part (it reads them from Apple Health) and deletes one it stored before.
- **Only new ones are posted.** On the first upload, a device stores the current time for the signed-in account. Only runs, rides and swims that end after it are posted. Older ones show in Training only. Signing in with another account starts again from that moment.
- **Upload from Apple Health.** `EnduranceFeedUploader` reads the runs, rides and swims added and deleted since its last anchor (`HKAnchoredObjectQuery`). It posts the added ones and removes the deleted ones it posted itself. A workout already on the server counts as posted, one already gone as removed. The anchor only moves after every request succeeded. Uploads run when the app becomes active and when Apple Health reports new workouts, also in the background. Only one runs at a time, and only while someone is signed in.
- **In the app.** A posted run, ride or swim shows "Posted to Feed" under the day in Training. The note on the endurance tabs says that finished ones are posted. In the Feed, its card shows distance, time and pace or speed instead of time, sets and volume; a sport the app doesn't know shows only the time.

## Consequences

- Runs, rides and swims leave the device: the server stores their sport, place, times, duration and distance. Heart rate, energy and routes are not uploaded.
- There is no setting to keep a run out of the Feed, as for strength workouts ([0051](0051-workout-feed-with-likes-and-reactions.md)).
- A run recorded by two apps (e.g. Workout and Strava) is posted twice.
- Deleting a run in Apple Health removes the post only if the device that posted it uploads again.
- Only devices that run the app post; a workout recorded while the app was never opened afterwards is posted the next time it is.
