//! Tools for food tracking (#42): search foods, track food, read the tracked food of a day.

use chrono::{DateTime, NaiveDate, Utc};
use rmcp::handler::server::wrapper::Parameters;
use rmcp::model::CallToolResult;
use rmcp::{ErrorData, tool, tool_router};
use schemars::JsonSchema;
use serde::Deserialize;
use sqlx::PgPool;
use uuid::Uuid;

use super::food_day::food_day;
use crate::error::ApiError;
use crate::food_entries;
use crate::food_entries::model::{FoodEntry, FoodEntryFields};
use crate::food_entries::validation::validate;
use crate::foods;
use crate::foods::model::{Food, FoodSearchParams};
use crate::mcp::server::Gym101Mcp;
use crate::mcp::tool_result::tool_result;
use crate::mcp::user::McpUser;
use crate::sync::entity_type::EntityType;
use crate::sync::transaction::{RecordStatus, UserTransaction};

#[derive(Deserialize, JsonSchema)]
pub struct SearchFoodsArgs {
    /// What to look for in the name and brand, at least 2 characters. Tolerates typos.
    pub query: String,
    /// Maximum number of foods to return, 1 to 50. Defaults to 20.
    pub limit: Option<i64>,
}

#[derive(Deserialize, JsonSchema)]
pub struct TrackFoodArgs {
    /// Id of the food, from search_foods.
    pub food_id: Uuid,
    /// Eaten amount in grams, more than 0.
    pub amount_grams: f64,
    /// When the food was eaten, RFC 3339 with the user's offset, e.g. "2026-12-09T07:45:00+01:00".
    /// Defaults to now.
    pub eaten_at: Option<DateTime<Utc>>,
}

#[derive(Deserialize, JsonSchema)]
pub struct FoodDayArgs {
    /// The day, e.g. "2026-12-09".
    pub date: NaiveDate,
    /// The user's time zone as IANA name, e.g. "Europe/Berlin". The day runs from midnight to
    /// midnight in it.
    pub time_zone: String,
}

#[tool_router(router = food_tools, vis = "pub(crate)")]
impl Gym101Mcp {
    /// Searches the food database (Open Food Facts) by name and brand, best matches first.
    /// Nutrient values are per 100 g; `serving_grams` is the size of one serving, if known.
    #[tool(annotations(read_only_hint = true))]
    async fn search_foods(&self, Parameters(args): Parameters<SearchFoodsArgs>) -> Result<CallToolResult, ErrorData> {
        let params = FoodSearchParams { query: args.query, limit: args.limit };
        tool_result(search(&self.pool, &params).await)
    }

    /// Tracks an amount of a food for the user. Calories and nutrients are calculated from the
    /// food's values per 100 g. It appears in the app after the next sync. Returns the tracked
    /// entry.
    #[tool]
    async fn track_food(&self, user: McpUser, Parameters(args): Parameters<TrackFoodArgs>) -> Result<CallToolResult, ErrorData> {
        let eaten_at = args.eaten_at.unwrap_or_else(Utc::now);
        tool_result(track(&self.pool, user.user_id, args.food_id, args.amount_grams, eaten_at).await)
    }

    /// Returns the food the user tracked on one day, earliest first, and the day's totals of
    /// calories and nutrients. Values the food data doesn't have count as 0 in the totals.
    #[tool(annotations(read_only_hint = true))]
    async fn get_food_day(&self, user: McpUser, Parameters(args): Parameters<FoodDayArgs>) -> Result<CallToolResult, ErrorData> {
        tool_result(food_day(&self.pool, user.user_id, args.date, &args.time_zone).await)
    }
}

async fn search(pool: &PgPool, params: &FoodSearchParams) -> Result<Vec<Food>, ApiError> {
    let search = params.validate()?;
    Ok(foods::repository::search(pool, &search).await?)
}

/// Stores a new food entry with an id generated here, like the create endpoint does with the
/// client's id.
async fn track(
    pool: &PgPool,
    user_id: Uuid,
    food_id: Uuid,
    amount_grams: f64,
    eaten_at: DateTime<Utc>,
) -> Result<FoodEntry, ApiError> {
    let food = foods::repository::get(pool, food_id).await?.ok_or(ApiError::NotFound)?;
    let fields = entry_fields(&food, amount_grams, eaten_at);
    validate(&fields)?;
    let id = Uuid::new_v4();
    let mut tx = UserTransaction::begin(pool, user_id, &[EntityType::FoodEntry.scope()]).await?;
    if tx.status(EntityType::FoodEntry, id).await? != RecordStatus::Unknown {
        return Err(ApiError::AlreadyExists);
    }
    let entry = food_entries::repository::save(&mut tx, id, &fields).await?;
    tx.commit().await?;
    Ok(entry)
}

/// The entry for an amount of a food: its values per 100 g scaled to the amount, like the app
/// does it (decision 0046).
fn entry_fields(food: &Food, amount_grams: f64, eaten_at: DateTime<Utc>) -> FoodEntryFields {
    let factor = amount_grams / 100.0;
    FoodEntryFields {
        food_id: food.id,
        name: food.name.clone(),
        amount_grams,
        eaten_at,
        energy_kcal: food.energy_kcal * factor,
        fat: food.fat * factor,
        carbohydrates: food.carbohydrates * factor,
        protein: food.protein * factor,
        saturated_fat: food.saturated_fat.map(|value| value * factor),
        sugars: food.sugars.map(|value| value * factor),
        fiber: food.fiber.map(|value| value * factor),
        salt: food.salt.map(|value| value * factor),
    }
}
