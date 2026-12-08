# 0029: Template pages with set tables

- **Date:** 2026-12-08
- **Status:** Accepted, "Start" added in [0031](0031-running-workouts-from-templates.md)
- **Replaces parts of:** [0026](0026-workout-templates.md) and [0027](0027-edit-template-sets-in-the-form.md) (layout of the template detail page and form), [0020](0020-large-navigation-titles-and-empty-states.md) (large navigation title on the template detail page)

## Context

The template pages should look like a reference design from another fitness app: a centered header, the exercises as cards, and the sets of each exercise as a table of rounded value cells. Colors stay the app's "Glut" design.

## Decision

- **Detail page:** a centered header with a strength icon in a dashed accent circle, the template name, and "6 exercises · 12 sets". The system navigation title is hidden (`.toolbar(removing: .title)`), the back button stays. Below: "Routine" with an "Edit" button (pencil, capsule) that opens the form. This replaces the "Edit" button in the navigation bar on this page.
- **Exercise cards:** an icon tile, the exercise name, and "Equipment · N sets", then the set table: a "Set" column with the set number in a circle and one column per value of the exercise's tracking type ("kg", "Reps", "Time", "Meters"), plus "Rest" (mm:ss). Values sit in rounded cells; reps show "12 reps", time "60 sec". On the detail page the rest column only shows if a set has a rest time.
- **Form:** the same cards, but every cell is editable in place: number cells open the number pad, the rest cell opens a dropdown of rest times. The rest column always shows. "Add Set" at the bottom of each card copies the last set. Tapping a set number offers "Delete Set" (not for the only set). The "⋯" button on a card offers "Remove Exercise". The form is a scroll view of cards instead of a `List`.
- **Not built:** the reference's "Schedule", "Start", and device picker; these features don't exist yet.

## Consequences

- Detail page and form share the set table (`WorkoutTemplates/SetTable/`), so both always look alike.
- Removing a set moves from swipe to the set number's menu, because the form is no longer a `List`.
- Exercises have no pictures; the icon tile shows a generic symbol.
