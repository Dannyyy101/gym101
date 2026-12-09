# 0055: Profile pictures of other users

- **Date:** 2026-12-09
- **Status:** Accepted

## Context

The feed ([0051](0051-workout-feed-with-likes-and-reactions.md)) should show the author's profile picture. The app only knew the signed-in user's own picture, from the `picture` claim of the ID token; the backend stored no pictures ([0042](0042-usernames-and-friendships.md)).

## Decision

- **The picture of the sign-in.** A user's picture is the `picture` of their sign-in (Google through Zitadel, [0022](0022-sign-in-with-google-via-zitadel.md)). There is no upload of own pictures.
- **The app sends it.** During a sync the app sends the URL with `PUT /me/picture` when it differs from the one it sent last (stored in `LocalAccount.sentPictureURL`). Without a `picture` claim nothing is sent; a stored picture is never removed. A URL the API refuses counts as sent, so it isn't retried with every sync.
- **Only trusted hosts.** Other users' apps load the picture, so the URL must be `https` on Google's image servers (`*.googleusercontent.com`) or on the Zitadel host from `AUTH_ISSUER`, at most 2048 characters. Anything else answers `422`.
- **Part of every user.** `UserSummary` gets an optional `picture_url`, so the feed, the friends lists and the user search return it. Anyone who can find a user by username sees their picture.
- **In the app.** The feed shows the author's picture in a circle; while it loads, or without a picture, the first letter of the username.

## Consequences

- New column `users.picture_url`.
- A changed Google picture reaches friends with the next sync after the user signs in again (the ID token holds the URL).
- The friends page and the user search don't show pictures yet, although the API returns them.
- If Google removes an old picture URL, friends see the first letter until the user's app sends the new one.
