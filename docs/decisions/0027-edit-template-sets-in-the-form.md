# 0027: Edit template sets directly in the form

- **Date:** 2026-12-08
- **Status:** Accepted
- **Replaces parts of:** [0026](0026-workout-templates.md) (how sets are edited in the app)

## Context

In the template form of [0026](0026-workout-templates.md), the sets of an exercise were edited on a separate page that opened when tapping the exercise. Sets should be editable on the same page as the rest of the template.

## Decision

- In the template form, every exercise is its own section: the exercise name is the section header, followed by its set rows (number fields and rest dropdown) and an "Add Set" row. "Add Exercise" is a section of its own at the end.
- Removing an exercise: an "⋯" menu in the section header with "Remove Exercise". Removing a set: swipe left on it, as before; the last set of an exercise can't be removed.
- Scrolling the form hides the keyboard, since the number pads have no return key.
- The separate set page (`TemplateExerciseEditorPage`) is removed.

## Consequences

- The whole template can be seen and edited without navigating.
- Long templates make a long form; the exercise names in the section headers keep it readable.
