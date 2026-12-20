# 0089: Select set values on tap and hide the keyboard on check

- **Date:** 2026-12-20
- **Status:** Accepted

## Context

Changing a set's reps or weight meant deleting the old value first, and the keyboard stayed open after checking a set off ([#92](https://github.com/Dannyyy101/gym101/issues/92)).

## Decision

- **Tapping a set cell selects its whole value**, so typing replaces it. This applies to every set cell (weight, reps, duration, distance), in the running workout and in the template form alike, because both use the same cell (`SetValueField`).
- **Tapping a set's check button ends editing and hides the keyboard**, both when checking off and when unchecking.
- The selection uses SwiftUI's `TextField(text:selection:)` (iOS 18). The keyboard is hidden by resigning the first responder, so the set rows don't need a shared focus state.

## Consequences

- To change only part of a value, the cursor has to be placed again after the tap.
- Hiding the keyboard ends editing of any focused field on the page, not only the set's own cells.
