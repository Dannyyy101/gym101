use serde::Serialize;
use serde_json::{Map, Value};

/// A food that passed the import filter, ready to be stored. Amounts are per 100 g.
#[derive(Serialize)]
pub struct ImportedFood {
    pub barcode: String,
    pub name: String,
    pub brand: Option<String>,
    pub quantity: Option<String>,
    /// Size of one serving in grams.
    pub serving_grams: Option<f64>,
    pub image_url: Option<String>,
    pub image_small_url: Option<String>,
    pub energy_kcal: f64,
    pub fat: f64,
    pub carbohydrates: f64,
    pub protein: f64,
    pub saturated_fat: Option<f64>,
    pub sugars: Option<f64>,
    pub fiber: Option<f64>,
    pub salt: Option<f64>,
    pub nutrients: Map<String, Value>,
}
