//! Tools that change and delete tracked food (decision 0065).

use chrono::{DateTime, Utc};
use rmcp::handler::server::wrapper::Parameters;
use rmcp::model::CallToolResult;
use rmcp::{ErrorData, tool, tool_router};
use schemars::JsonSchema;
use serde::{Deserialize, Serialize};
use sqlx::PgPool;
use uuid::Uuid;

use crate::error::ApiError;
use crate::food_entries::model::{FoodEntry, FoodEntryFields};
use crate::food_entries::repository;
use crate::food_entries::validation::validate;
use crate::mcp::server::Gym101Mcp;
use crate::mcp::tool_result::tool_result;
use crate::mcp::user::McpUser;
use crate::sync::entity_type::EntityType;
use crate::sync::transaction::{RecordStatus, UserTransaction};

#[derive(Deserialize, JsonSchema)]
pub struct UpdateTrackedFoodArgs {
    /// Id of the tracked entry, from get_food_day (not the id of the food).
    pub entry_id: Uuid,
    /// New eaten amount in grams, more than 0. Omit it to keep the amount.
    pub amount_grams: Option<f64>,
    /// New time the food was eaten, RFC 3339 with the user's offset, e.g.
    /// "2026-12-09T07:45:00+01:00". Omit it to keep the time.
    pub eaten_at: Option<DateTime<Utc>>,
}

#[derive(Deserialize, JsonSchema)]
pub struct DeleteTrackedFoodArgs {
    /// Id of the tracked entry, from get_food_day (not the id of the food).
    pub entry_id: Uuid,
}

/// The answer after an entry was deleted.
#[derive(Serialize)]
struct DeletedFoodEntry {
    deleted_entry_id: Uuid,
}

#[tool_router(router = food_change_tools, vis = "pub(crate)")]
impl Gym101Mcp {
    /// Changes the amount or the time of a food the user tracked. Calories and nutrients are
    /// scaled with the amount. It appears in the app after the next sync. Returns the changed
    /// entry. To change which food was eaten, delete the entry and track the other food.
    #[tool]
    async fn update_tracked_food(
        &self,
        user: McpUser,
        Parameters(args): Parameters<UpdateTrackedFoodArgs>,
    ) -> Result<CallToolResult, ErrorData> {
        tool_result(update(&self.pool, user.user_id, args).await)
    }

    /// Deletes a food the user tracked. It disappears from the app after the next sync.
    #[tool(annotations(destructive_hint = true))]
    async fn delete_tracked_food(
        &self,
        user: McpUser,
        Parameters(args): Parameters<DeleteTrackedFoodArgs>,
    ) -> Result<CallToolResult, ErrorData> {
        tool_result(delete(&self.pool, user.user_id, args.entry_id).await)
    }
}

/// Stores the changed values of one of the user's entries.
async fn update(pool: &PgPool, user_id: Uuid, args: UpdateTrackedFoodArgs) -> Result<FoodEntry, ApiError> {
    let mut tx = UserTransaction::begin(pool, user_id, &[EntityType::FoodEntry.scope()]).await?;
    let entry = repository::get(tx.conn(), user_id, args.entry_id).await?.ok_or(ApiError::NotFound)?;
    let fields = changed_fields(entry.fields, args.amount_grams, args.eaten_at);
    validate(&fields)?;
    let entry = repository::save(&mut tx, args.entry_id, &fields).await?;
    tx.commit().await?;
    Ok(entry)
}

/// The entry's fields with the new amount and time, where given.
fn changed_fields(fields: FoodEntryFields, amount_grams: Option<f64>, eaten_at: Option<DateTime<Utc>>) -> FoodEntryFields {
    let fields = match amount_grams {
        Some(amount_grams) => scaled_to(fields, amount_grams),
        None => fields,
    };
    FoodEntryFields { eaten_at: eaten_at.unwrap_or(fields.eaten_at), ..fields }
}

/// The entry's totals for another amount. They are scaled from the entry itself, not from the
/// food, so the entry keeps the values it was tracked with (decision 0046).
fn scaled_to(fields: FoodEntryFields, amount_grams: f64) -> FoodEntryFields {
    let factor = amount_grams / fields.amount_grams;
    FoodEntryFields {
        amount_grams,
        energy_kcal: fields.energy_kcal * factor,
        fat: fields.fat * factor,
        carbohydrates: fields.carbohydrates * factor,
        protein: fields.protein * factor,
        saturated_fat: fields.saturated_fat.map(|value| value * factor),
        sugars: fields.sugars.map(|value| value * factor),
        fiber: fields.fiber.map(|value| value * factor),
        salt: fields.salt.map(|value| value * factor),
        ..fields
    }
}

/// Deletes one of the user's entries.
async fn delete(pool: &PgPool, user_id: Uuid, entry_id: Uuid) -> Result<DeletedFoodEntry, ApiError> {
    let mut tx = UserTransaction::begin(pool, user_id, &[EntityType::FoodEntry.scope()]).await?;
    if tx.status(EntityType::FoodEntry, entry_id).await? != RecordStatus::Live {
        return Err(ApiError::NotFound);
    }
    repository::remove(&mut tx, entry_id).await?;
    tx.commit().await?;
    Ok(DeletedFoodEntry { deleted_entry_id: entry_id })
}
