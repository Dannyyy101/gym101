use serde::{Deserialize, Serialize};
use utoipa::{IntoParams, ToSchema};
use uuid::Uuid;

/// A food from the Open Food Facts export (decision 0045). All nutrient amounts are per 100 g.
#[derive(Serialize, ToSchema)]
#[schema(example = json!({
    "id": "0f6c3b1e-9a4d-4c7e-8b2a-5d1e7f9a3c6b",
    "barcode": "4001724819950",
    "name": "Oat Flakes",
    "brand": "Kölln",
    "quantity": "500 g",
    "serving_grams": 40,
    "image_url": null,
    "image_small_url": null,
    "energy_kcal": 370,
    "fat": 7,
    "carbohydrates": 61,
    "protein": 13.5,
    "saturated_fat": 1.3,
    "sugars": 1.4,
    "fiber": 10.5,
    "salt": 0.02,
    "nutrients": { "iron": 0.0046 }
}))]
pub struct Food {
    pub id: Uuid,
    /// EAN or UPC code, 8 to 14 digits.
    pub barcode: String,
    pub name: String,
    pub brand: Option<String>,
    /// Package size as written on the product, e.g. "500 g".
    pub quantity: Option<String>,
    /// Size of one serving in grams, if the product has one.
    pub serving_grams: Option<f64>,
    /// Link to the product image on images.openfoodfacts.org.
    pub image_url: Option<String>,
    /// Link to a small version of the product image.
    pub image_small_url: Option<String>,
    /// Energy in kilocalories per 100 g.
    pub energy_kcal: f64,
    /// Fat in grams per 100 g.
    pub fat: f64,
    /// Carbohydrates in grams per 100 g.
    pub carbohydrates: f64,
    /// Protein in grams per 100 g.
    pub protein: f64,
    pub saturated_fat: Option<f64>,
    pub sugars: Option<f64>,
    pub fiber: Option<f64>,
    pub salt: Option<f64>,
    /// Every further nutrient of the export (vitamins, minerals, ...) per 100 g, by nutrient name.
    #[schema(value_type = Object)]
    pub nutrients: serde_json::Value,
}

/// Query parameters of the food search.
#[derive(Deserialize, IntoParams)]
#[into_params(parameter_in = Query)]
pub struct FoodSearchParams {
    /// What to look for in the name and brand, at least 2 characters. Tolerates typos.
    #[param(example = "oat flakes")]
    pub query: String,
    /// Maximum number of foods to return, 1 to 50. Defaults to 20.
    #[param(minimum = 1, maximum = 50)]
    pub limit: Option<i64>,
}
