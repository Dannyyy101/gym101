# 0020: Large navigation titles and system empty states

- **Date:** 2026-12-08
- **Status:** Accepted

## Context

[0019](0019-save-in-toolbar-swipe-to-delete-title-case.md) kept the page title in the content, below the navigation bar. On the exercise list this left an empty navigation bar with only the back and "+" buttons, a gap, and then a custom `PageTitle` row inside the list. The Training tab hid its navigation bar and drew its own title, and the empty exercise list showed a card with a sentence. Apple's own apps (Reminders, Contacts, Notes, Settings) don't do any of this.

## Decision

Following [0018](0018-follow-apple-interaction-patterns.md):

- **Page titles:** every page shows its title as the system large navigation title (`.navigationTitle` with `.navigationBarTitleDisplayMode(.large)`). The title sits directly below the back and toolbar buttons and collapses into the navigation bar when the page scrolls. This applies to the Training tab, the exercise list, and the exercise detail page (title: the exercise name). Sheets (create and edit forms) keep their inline title.
- **No custom title view:** `PageTitle` is removed. Content below the title (such as the category label and pills on the detail page) stays in the content.
- **Title color:** `NavigationBarStyle.apply()`, called once at launch, colors the inline and large navigation titles with `AppColor.text`. Font and size stay the system ones, so the bar behaves exactly like in Apple's apps.
- **Empty lists:** an empty list shows the system `ContentUnavailableView` (icon, Title Case title, sentence-case hint) as an overlay, like "No Notes" in Notes. For exercises: dumbbell icon, "No Exercises", "Tap + to create one."
- This replaces the sentence "The page title stays in the content below" of 0019. Everything else in 0019 stays.

## Consequences

- Titles use the system large title size (34 pt) instead of the former 24 pt.
- When scrolled, the title stays visible in the navigation bar, so it is always clear which page is open.
- Long exercise names are shortened by the system in the large title instead of wrapping.
- New pages get their title from `.navigationTitle`, not from a view in their content.
