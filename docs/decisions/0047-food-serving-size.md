# 0047: Serving size of a food

- **Date:** 2026-12-09
- **Status:** Accepted

## Context

Tracking food only by grams is awkward for packaged products ("1 bar", "1 portion"). The Open Food Facts export has `serving_size` (free text such as "40g" or "2 serving (250 g)") and `serving_quantity` (a number: the serving in grams or milliliters). About 27 % of the German products have one. There is only one serving per product; no other Open Food Facts export has more ([0045](0045-open-food-facts-as-food-source.md)).

## Decision

- **Backend.** The `foods` table gets `serving_grams` (migration 0016), filled from `serving_quantity` by the import. Values that are not a number, not above 0, or above 1000 are left empty. The food endpoints return it as `serving_grams`. The free text `serving_size` is not stored.
- **Refreshing.** Foods imported before this change get `serving_grams` with the next run of `import_foods`, which updates by barcode.
- **iOS.** The amount page offers "Grams" or "Serving" when the food has a serving size. For servings the user enters a number (e.g. 1.5) and the app converts it to grams. Entries keep storing grams only ([0046](0046-food-endpoints-and-tracked-food-entries.md)).

## Consequences

- Foods without a serving size can only be tracked in grams.
- For drinks, `serving_quantity` may be milliliters; the app treats it as grams (1 ml = 1 g).
- Servings are as good as the user-contributed data: wrong values stay wrong.
