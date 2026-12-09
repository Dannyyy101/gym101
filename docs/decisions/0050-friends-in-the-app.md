# 0050: Friends in the app

- **Date:** 2026-12-09
- **Status:** Accepted

## Context

The backend for friendships exists ([0042](0042-usernames-and-friendships.md)). The app needs a place to add friends, answer requests and see and remove friends (#15, #16). Until now, tapping the profile picture asked to sign out.

## Decision

- **Entry point:** tapping the profile picture opens an account sheet, like in the App Store ([0018](0018-follow-apple-interaction-patterns.md)). It has "Friends" and "Sign Out" (same confirmation as before).
- **Friends page:** incoming requests with "Decline" and "Accept", below them the friends by username. Swiping a friend to the left removes them without a confirmation ([0019](0019-save-in-toolbar-swipe-to-delete-title-case.md)). "+" opens the search.
- **Adding:** a sheet searches usernames from 2 characters after a short pause and shows only the first page of results; typing more narrows them. "Add" sends the request.
- **Online only:** the lists are loaded from the API each time and not stored on the device.

## Consequences

- Signing out takes one more tap.
- Without a connection the friends page shows no data.
- Sent requests are not listed and can't be cancelled in the app, although the API supports both.
- New requests are only seen when the friends page is opened; there is no badge or notification.
