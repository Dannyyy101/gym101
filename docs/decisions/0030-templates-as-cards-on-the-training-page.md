# 0030: Templates as sideways-scrolling cards on the Training page

- **Date:** 2026-12-08
- **Status:** Accepted
- **Replaces parts of:** [0026](0026-workout-templates.md) (the "Templates" card on the Training page)

## Context

The templates should be on the Training page itself, as cards that scroll sideways, like the "Routines" of a reference fitness app, in the app's own colors.

## Decision

- The Training page starts with a "Templates" section: the title, a "⋯" button whose menu offers "Show All Templates" (the existing list with swipe to delete), and a "+" button that opens the form for a new template.
- Below, every template is a card (230 × 180) in a horizontal scroll view that snaps to the cards and scrolls out to the screen edges. A card shows a strength icon in the accent color, the name, and "N exercises · N sets" on the surface color with a soft accent glow from the top left. Tapping a card opens the template; its "⋯" menu offers "Edit" (opens the form) and "Delete Template" (asks first).
- Without templates the section shows a dashed empty slot, "No templates yet. Tap to create one.", which opens the form.
- The former "Templates" card that linked to the list is removed. The "Exercises" card stays below.

## Consequences

- Templates are one tap away from the Training page.
- The template list stays for managing many templates at once; it is reached through "⋯".
