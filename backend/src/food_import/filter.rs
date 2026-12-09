//! Rules that keep implausible or incomplete products out of the database.

const COUNTRY_TAG: &str = "en:germany";
const MIN_BARCODE_LENGTH: usize = 8;
const MAX_BARCODE_LENGTH: usize = 14;
const MAX_KCAL_PER_100G: f64 = 900.0;
const MAX_GRAMS_PER_100G: f64 = 100.0;

/// Whether the product is sold in Germany. `countries_tags` is a comma-separated tag list.
pub fn is_sold_in_germany(countries_tags: &str) -> bool {
    countries_tags
        .split(',')
        .any(|tag| tag.trim() == COUNTRY_TAG)
}

/// Whether the code is a GTIN (EAN-8, UPC-A, EAN-13 or GTIN-14): only digits, 8 to 14 of them.
pub fn is_valid_barcode(barcode: &str) -> bool {
    (MIN_BARCODE_LENGTH..=MAX_BARCODE_LENGTH).contains(&barcode.len())
        && barcode.chars().all(|c| c.is_ascii_digit())
}

/// Whether the energy and the three macros are physically possible for 100 g of food.
pub fn are_plausible_macros(kcal: f64, fat: f64, carbohydrates: f64, protein: f64) -> bool {
    let grams = [fat, carbohydrates, protein];
    (0.0..=MAX_KCAL_PER_100G).contains(&kcal)
        && grams.iter().all(|g| (0.0..=MAX_GRAMS_PER_100G).contains(g))
        && grams.iter().sum::<f64>() <= MAX_GRAMS_PER_100G
}

/// Whether a further nutrient value is usable: a finite, non-negative number.
pub fn is_plausible_nutrient(value: f64) -> bool {
    value.is_finite() && value >= 0.0
}

/// Largest serving size in grams that is believable; larger values are usually the whole package
/// or a unit mistake.
const MAX_SERVING_GRAMS: f64 = 1000.0;

/// Whether the serving size in grams is more than 0 and not more than 1000.
pub fn is_plausible_serving(grams: f64) -> bool {
    grams > 0.0 && grams <= MAX_SERVING_GRAMS
}
