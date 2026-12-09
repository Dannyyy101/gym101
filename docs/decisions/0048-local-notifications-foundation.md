# 0048: Local notifications as the notification foundation

- **Date:** 2026-12-09
- **Status:** Accepted

## Context

Epic #36 asks for notifications after a training and when the night's health data is available. Open question: local (sent by the app) or pushed from the backend (APNs)?

## Decision

- All notifications are local. There is no APNs setup, device registration or backend sender for now.
- The app asks for the notification permission once at launch (the system shows its dialog only the first time).
- A notification carries a `NotificationRoute` (the id of a tab) in its `userInfo`. Tapping it selects that tab and goes back to its main view.
- Notifications show as banners while the app is open.
- Each notification is sent with `LocalNotificationSender`; the event notifications (#38, #39) are added as separate pieces on top of it.

## Consequences

- Notifications only arrive when the app runs or is woken up by the system; there is no delivery while it is suspended without a trigger.
- Pushing from the backend later is a new, additive piece (device registration and sender); the tap handling and routes stay as they are.
- Routes open a tab, not a page deeper in it.
