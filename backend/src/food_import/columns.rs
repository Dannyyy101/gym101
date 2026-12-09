use csv::StringRecord;

/// Columns of the export that are not nutrients although they end in `_100g`.
const NOT_NUTRIENTS: [&str; 7] = [
    "nutrition-score-fr",
    "nutrition-score-uk",
    "carbon-footprint",
    "carbon-footprint-from-meat-or-fish",
    "glycemic-index",
    "ph",
    "water-hardness",
];

/// Columns that have their own field in the `foods` table instead of an entry in `nutrients`.
const OWN_COLUMNS: [&str; 8] = [
    "energy-kcal",
    "fat",
    "saturated-fat",
    "carbohydrates",
    "sugars",
    "fiber",
    "proteins",
    "salt",
];

const PER_100G: &str = "_100g";

/// Positions of the columns the import reads, found by name in the header row.
pub struct Columns {
    pub barcode: usize,
    pub name: usize,
    pub brands: usize,
    pub countries: usize,
    pub quantity: usize,
    pub serving_quantity: usize,
    pub image_url: usize,
    pub image_small_url: usize,
    pub energy_kcal: usize,
    pub fat: usize,
    pub carbohydrates: usize,
    pub protein: usize,
    pub saturated_fat: usize,
    pub sugars: usize,
    pub fiber: usize,
    pub salt: usize,
    /// Every other nutrient column: its name without the `_100g` suffix and its position.
    pub other_nutrients: Vec<(String, usize)>,
}

impl Columns {
    /// Finds all columns in the header row. Fails naming the first required column that is missing.
    pub fn from_headers(headers: &StringRecord) -> Result<Self, String> {
        let find = |name: &str| {
            headers
                .iter()
                .position(|header| header == name)
                .ok_or_else(|| format!("the export has no column `{name}`"))
        };
        Ok(Self {
            barcode: find("code")?,
            name: find("product_name")?,
            brands: find("brands")?,
            countries: find("countries_tags")?,
            quantity: find("quantity")?,
            serving_quantity: find("serving_quantity")?,
            image_url: find("image_url")?,
            image_small_url: find("image_small_url")?,
            energy_kcal: find("energy-kcal_100g")?,
            fat: find("fat_100g")?,
            carbohydrates: find("carbohydrates_100g")?,
            protein: find("proteins_100g")?,
            saturated_fat: find("saturated-fat_100g")?,
            sugars: find("sugars_100g")?,
            fiber: find("fiber_100g")?,
            salt: find("salt_100g")?,
            other_nutrients: other_nutrient_columns(headers),
        })
    }
}

fn other_nutrient_columns(headers: &StringRecord) -> Vec<(String, usize)> {
    headers
        .iter()
        .enumerate()
        .filter_map(|(position, header)| Some((header.strip_suffix(PER_100G)?, position)))
        .filter(|(name, _)| !OWN_COLUMNS.contains(name) && !NOT_NUTRIENTS.contains(name))
        .map(|(name, position)| (name.to_string(), position))
        .collect()
}
