use sqlx::PgPool;
use sqlx::types::Json;

use super::food::ImportedFood;

/// Inserts the foods, or updates the ones whose barcode is already stored.
pub async fn upsert(pool: &PgPool, foods: &[ImportedFood]) -> Result<(), sqlx::Error> {
    sqlx::query(
        "INSERT INTO foods (barcode, name, brand, quantity, serving_grams, image_url, image_small_url, energy_kcal, fat,
                            carbohydrates, protein, saturated_fat, sugars, fiber, salt, nutrients)
         SELECT barcode, name, brand, quantity, serving_grams, image_url, image_small_url, energy_kcal, fat,
                carbohydrates, protein, saturated_fat, sugars, fiber, salt, nutrients
         FROM jsonb_to_recordset($1) AS food(
             barcode TEXT, name TEXT, brand TEXT, quantity TEXT, serving_grams DOUBLE PRECISION, image_url TEXT, image_small_url TEXT,
             energy_kcal DOUBLE PRECISION, fat DOUBLE PRECISION, carbohydrates DOUBLE PRECISION,
             protein DOUBLE PRECISION, saturated_fat DOUBLE PRECISION, sugars DOUBLE PRECISION,
             fiber DOUBLE PRECISION, salt DOUBLE PRECISION, nutrients JSONB)
         ON CONFLICT (barcode) DO UPDATE SET
             name = EXCLUDED.name, brand = EXCLUDED.brand, quantity = EXCLUDED.quantity, serving_grams = EXCLUDED.serving_grams,
             image_url = EXCLUDED.image_url, image_small_url = EXCLUDED.image_small_url,
             energy_kcal = EXCLUDED.energy_kcal, fat = EXCLUDED.fat,
             carbohydrates = EXCLUDED.carbohydrates, protein = EXCLUDED.protein,
             saturated_fat = EXCLUDED.saturated_fat, sugars = EXCLUDED.sugars, fiber = EXCLUDED.fiber,
             salt = EXCLUDED.salt, nutrients = EXCLUDED.nutrients",
    )
    .bind(Json(foods))
    .execute(pool)
    .await?;
    Ok(())
}
