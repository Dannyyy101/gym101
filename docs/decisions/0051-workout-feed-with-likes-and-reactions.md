# 0051: Workout feed with likes and emoji reactions

- **Date:** 2026-12-09
- **Status:** Accepted, extended by [0082](0082-post-runs-rides-and-swims-to-the-feed.md) (runs, rides and swims in the feed)

## Context

Finished workouts were only visible to the user who did them ([0031](0031-running-workouts-from-templates.md)). Like in Strava, a finished workout should show up in a feed, where friends ([0042](0042-usernames-and-friendships.md)) can like it and react to it with an emoji. The feed gets a fifth tab.

## Decision

- **Who sees what.** The feed shows the finished workouts of the signed-in user and of their friends, newest `ended_at` first. Every workout appears automatically; there is no setting to hide one. Only users with a username appear, as in the friends feature. Ending a friendship removes the other user's workouts from the feed; their likes and reactions stay stored but are no longer shown.
- **A post is a workout.** A post has no id of its own; it is the workout. `GET /feed` returns paginated `FeedPost`s: the author (`UserSummary`), the full `Workout`, the number of likes, whether the signed-in user liked it, the reactions as `(emoji, count)` sorted by count, and the signed-in user's own reaction. The app computes duration, sets and volume itself, so it can show more of the workout later without changing the API.
- **Likes.** One like per user and workout. `PUT /feed/{workout_id}/like` likes, `DELETE /feed/{workout_id}/like` unlikes; both are idempotent.
- **Emoji reactions.** Like a tapback in Messages ([0018](0018-follow-apple-interaction-patterns.md)): at most one reaction per user and workout; a new one replaces the old one. `PUT /feed/{workout_id}/reaction` with `{ "emoji": "🔥" }` sets it, `DELETE /feed/{workout_id}/reaction` removes it. The server accepts any single emoji (checked with the `emojis` crate, including skin tones), so the app can offer more emojis later without a server change. The app offers a fixed set: 🔥 💪 👏 🎉 😮 😂.
- **Likes and reactions are separate.** A user can like a workout and react to it at the same time.
- **Own workouts too.** Users can like and react to their own workouts, the same as their friends' ones.
- **Writes answer with the post.** Every like and reaction endpoint returns the updated `FeedPost`, so the app replaces one card without reloading the feed. Workouts the user can't see answer `404`.
- **Online only, like friends ([0050](0050-friends-in-the-app.md)).** The feed, likes and reactions are plain endpoints, not part of the sync. The app loads the feed from the API every time and does not store it on the device. A workout appears once the device that finished it has synced it.
- **Exercise names come from the device.** Exercises are shared ([0024](0024-shared-exercises.md)), so the app resolves a friend's exercise ids with its local copy, like the success screen ([0049](0049-workout-success-screen.md)).
- **In the app.** "Feed" is the fifth tab. Each post is a card with the author, the time, the workout name, time, sets and volume, and the exercises with their set count. Below are the like button with the number of likes, the reactions as chips, and a button that opens the emoji choices; tapping one's own reaction again removes it. The like and the reaction change on the card right away and are corrected with the server's answer; if the request fails, an alert says so and the card goes back. Pull down reloads, scrolling to the end loads the next page.

## Consequences

- New tables `workout_likes` and `workout_reactions`; deleting a workout deletes its likes and reactions.
- New dependency `emojis` in the backend.
- All of a user's workouts, including those finished before this change, are visible to their friends.
- There is no list of who liked or reacted, no comments, no notifications about likes or reactions, and no badge for new posts.
- Without a connection the feed tab shows no data.
