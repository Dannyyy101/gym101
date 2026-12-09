# 0046: Food endpoints and tracked food entries

- **Date:** 2026-12-09
- **Status:** Accepted

## Context

Epic #28 (calorie tracker). The app needs to search foods (#30) and to store what a user tracked (#31), so it can show a daily overview and a timeline. Foods are shared reference data ([0045](0045-open-food-facts-as-food-source.md)); tracked food is user data and follows the sync core ([0021](0021-sync-core-for-all-data-types.md)).

## Decision

- **Food endpoints (plain REST, not synced).** `GET /foods?query=&limit=` searches name and brand (substring or similar by trigram, exact substring matches first, at most 50 results, not paginated: refine the query). `GET /foods/{id}` and `GET /foods/barcode/{barcode}` return one food with all its nutrients.
- **Tracked food is a sync type `food_entry`** in the user scope, like workouts: it is pushed with `POST /sync/push` and read from `GET /sync/changes`. The per-record REST endpoints `/food-entries` (create, list, get, update, delete) exist as well, for Bruno and tools.
- **An entry keeps a copy of the values.** Fields: `food_id` (no foreign key), `name`, `amount_grams`, `eaten_at`, and the totals for the tracked amount: `energy_kcal`, `fat`, `carbohydrates`, `protein`, and optional `saturated_fat`, `sugars`, `fiber`, `salt`. The client calculates the totals from the food's values per 100 g. So the timeline and the daily overview work offline, without the food table, and do not change when the food data is refreshed.
- **List by time range.** `GET /food-entries?from=&to=` takes timestamps, so the client decides what "a day" is in the user's time zone. Entries are ordered by `eaten_at`, paginated by cursor.
- **Daily goals (iOS).** The daily overview measures against 3000 kcal. The macro goals follow from it: 50 % of the calories from carbohydrates (4 kcal/g), 20 % from protein (4 kcal/g), 30 % from fat (9 kcal/g). All goals are constants in one place (`NutritionGoals`); the further nutrients (sugar, fiber, saturated fat, salt) have no goal and show their sum only. A goals editor is a separate issue.
- **Daily overview (iOS).** The Nutrition tab shows a day button ("Today ⌄") that opens a calendar sheet instead of previous/next arrows. Below it: calories, the three macro rings (carbs blue, protein green, fat orange), the timeline of the day's entries, and the further nutrients. It reads the synced entries from the local database.

## Consequences

- The app needs the food endpoints only when it adds food (#34); the daily overview and the timeline read the local copy of the synced entries.
- A tracked entry is not updated when the food changes in the database.
- `foods` search is not paginated; a very common query returns only the best 50.
