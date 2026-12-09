use sqlx::{AssertSqlSafe, FromRow, PgPool};
use uuid::Uuid;

use super::model::Food;
use super::search::FoodSearch;

/// Columns selected for a food. Only constants like these may be put into SQL with `format!`
/// (wrapped in `AssertSqlSafe`); values are always bound as parameters.
const FOOD_COLUMNS: &str = "id, barcode, name, brand, quantity, serving_grams, image_url, image_small_url, energy_kcal, fat, \
     carbohydrates, protein, saturated_fat, sugars, fiber, salt, nutrients";

#[derive(FromRow)]
struct FoodRow {
    id: Uuid,
    barcode: String,
    name: String,
    brand: Option<String>,
    quantity: Option<String>,
    serving_grams: Option<f64>,
    image_url: Option<String>,
    image_small_url: Option<String>,
    energy_kcal: f64,
    fat: f64,
    carbohydrates: f64,
    protein: f64,
    saturated_fat: Option<f64>,
    sugars: Option<f64>,
    fiber: Option<f64>,
    salt: Option<f64>,
    nutrients: serde_json::Value,
}

impl From<FoodRow> for Food {
    fn from(row: FoodRow) -> Self {
        Food {
            id: row.id,
            barcode: row.barcode,
            name: row.name,
            brand: row.brand,
            quantity: row.quantity,
            serving_grams: row.serving_grams,
            image_url: row.image_url,
            image_small_url: row.image_small_url,
            energy_kcal: row.energy_kcal,
            fat: row.fat,
            carbohydrates: row.carbohydrates,
            protein: row.protein,
            saturated_fat: row.saturated_fat,
            sugars: row.sugars,
            fiber: row.fiber,
            salt: row.salt,
            nutrients: row.nutrients,
        }
    }
}

/// Foods whose name or brand contains the search text or is similar to it, most similar first.
pub async fn search(pool: &PgPool, search: &FoodSearch) -> Result<Vec<Food>, sqlx::Error> {
    let sql = format!(
        "SELECT {FOOD_COLUMNS}
         FROM foods
         WHERE search_text LIKE $1 OR search_text % $2
         ORDER BY (search_text LIKE $1) DESC, similarity(search_text, $2) DESC, id
         LIMIT $3"
    );
    let rows: Vec<FoodRow> = sqlx::query_as(AssertSqlSafe(sql))
        .bind(&search.pattern)
        .bind(&search.text)
        .bind(search.limit)
        .fetch_all(pool)
        .await?;
    Ok(rows.into_iter().map(Food::from).collect())
}

/// The food with this id.
pub async fn get(pool: &PgPool, id: Uuid) -> Result<Option<Food>, sqlx::Error> {
    let sql = format!("SELECT {FOOD_COLUMNS} FROM foods WHERE id = $1");
    let row: Option<FoodRow> = sqlx::query_as(AssertSqlSafe(sql)).bind(id).fetch_optional(pool).await?;
    Ok(row.map(Food::from))
}

/// The food with this barcode.
pub async fn get_by_barcode(pool: &PgPool, barcode: &str) -> Result<Option<Food>, sqlx::Error> {
    let sql = format!("SELECT {FOOD_COLUMNS} FROM foods WHERE barcode = $1");
    let row: Option<FoodRow> = sqlx::query_as(AssertSqlSafe(sql)).bind(barcode).fetch_optional(pool).await?;
    Ok(row.map(Food::from))
}
