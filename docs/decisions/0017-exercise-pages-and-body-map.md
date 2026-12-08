# 0017: Exercise pages and body map

- **Date:** 2026-12-08
- **Status:** Accepted

## Context

The training section needs pages to list, view, create, and edit exercises, and a visual way to show and choose which body parts an exercise works and how hard (1 to 5).

## Decision

- **Navigation:** the Training page has an "Exercises" card that opens the exercise list. The list opens the detail page. Create and edit open the same form as a sheet.
- **Body map:** a front and a back silhouette drawn in code with CoreGraphics (`Exercises/BodyMap/`), on a 200 × 460 grid. Each muscle region is keyed by the API body part value, so the map and the API share one list. The left side of the body is the mirrored right side.
- **Intensity:** a worked muscle is filled with the accent color, more opaque the higher the intensity. Rows below the map list the body parts with their intensity (dots on the detail page, a 1 to 5 picker in the form).
- **Editing:** tapping a muscle in the form adds it with intensity 3 and selects it. It can be removed from its row.
- **Color scheme:** the app always uses the dark "Glut" design, so it sets `.preferredColorScheme(.dark)`.

## Consequences

- No image assets or third-party libraries are needed, and the map scales to any size.
- A new body part in the API needs a new region in `BodyMapGeometry` to show up on the map. Until then it only appears in the list below the map.
- There is no light mode.
