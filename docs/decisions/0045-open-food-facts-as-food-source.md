# 0045: Open Food Facts as the food source

- **Date:** 2026-12-09
- **Status:** Accepted

## Context

Epic #28 (calorie tracker) needs food data: name, brand, barcode, calories, macros and further nutrients, searchable by name and by barcode. [Open Food Facts](https://world.openfoodfacts.org/data) publishes a nightly CSV export of its whole database (about 1 GB gzipped, 10 GB unpacked).

## Decision

- **Source and scope.** The CSV export is imported into the `foods` table. Only products sold in Germany (`countries_tags` contains `en:germany`) are kept.
- **Plain table, no sync.** `foods` is shared reference data that nobody edits in the app. It is not part of the sync core ([0021](0021-sync-core-for-all-data-types.md)); the app reads it through plain endpoints (#30).
- **Columns.** `barcode` (unique), `name`, `brand` (first of the listed brands), `quantity`, `image_url`, `image_small_url`. Energy (kcal), fat, carbohydrates and protein are required; saturated fat, sugars, fiber and salt are optional. All amounts are per 100 g. Every further `*_100g` column of the export (vitamins, minerals, ...) goes into the `nutrients` JSONB column by nutrient name, so all nutrients are available without a column each.
- **Images are URLs only.** The export contains links to images on `images.openfoodfacts.org`. We store the links, not the files; many products have none. The data is under the ODbL and the images under CC BY-SA, so the app must show an attribution (iOS, not part of this issue).
- **Search.** `search_text` is a generated column with the lower-case name and brand, with a trigram (`pg_trgm`) GIN index. It serves substring, prefix and typo-tolerant search. Barcode lookup uses the unique index.
- **Cleaning at import.** Rows are skipped if the barcode is not 8 to 14 digits, the name is empty, energy or a macro is missing, energy is outside 0 to 900 kcal, a macro is outside 0 to 100 g, or fat + carbohydrates + protein exceed 100 g. Optional values that are negative or not numbers are left empty.
- **Rust binary.** `cargo run --release --bin import_foods -- <export.csv.gz>` streams the file (gzip is decompressed on the fly) and upserts by barcode in batches of 1000, so it can be rerun to refresh the data. It does not run at server start and does not apply migrations.

## Consequences

- Products from other countries are not found until the filter is widened.
- Open Food Facts data is user-contributed; wrong values that pass the plausibility checks end up in the database.
- Refreshing the data is a manual step. Products removed from the export stay in `foods`.
