use std::collections::HashMap;

use chrono::{DateTime, Utc};
use sqlx::{AssertSqlSafe, FromRow, PgConnection, PgPool};
use uuid::Uuid;

use super::model::{FoodEntry, FoodEntryFields, FoodEntryRange, FoodEntrySortKey};
use crate::pagination::PageRequest;
use crate::sync::entity_type::EntityType;
use crate::sync::transaction::UserTransaction;

/// Columns selected for a food entry. Only constants like these may be put into SQL with
/// `format!` (wrapped in `AssertSqlSafe`); values are always bound as parameters.
const ENTRY_COLUMNS: &str = "id, creator_id, version, created_at, updated_at, food_id, name, amount_grams, eaten_at, \
     energy_kcal, fat, carbohydrates, protein, saturated_fat, sugars, fiber, salt";

#[derive(FromRow)]
struct EntryRow {
    id: Uuid,
    creator_id: Uuid,
    version: i64,
    created_at: DateTime<Utc>,
    updated_at: DateTime<Utc>,
    food_id: Uuid,
    name: String,
    amount_grams: f64,
    eaten_at: DateTime<Utc>,
    energy_kcal: f64,
    fat: f64,
    carbohydrates: f64,
    protein: f64,
    saturated_fat: Option<f64>,
    sugars: Option<f64>,
    fiber: Option<f64>,
    salt: Option<f64>,
}

impl From<EntryRow> for FoodEntry {
    fn from(row: EntryRow) -> Self {
        FoodEntry {
            id: row.id,
            creator_id: row.creator_id,
            version: row.version,
            created_at: row.created_at,
            updated_at: row.updated_at,
            fields: FoodEntryFields {
                food_id: row.food_id,
                name: row.name,
                amount_grams: row.amount_grams,
                eaten_at: row.eaten_at,
                energy_kcal: row.energy_kcal,
                fat: row.fat,
                carbohydrates: row.carbohydrates,
                protein: row.protein,
                saturated_fat: row.saturated_fat,
                sugars: row.sugars,
                fiber: row.fiber,
                salt: row.salt,
            },
        }
    }
}

/// Creates or replaces a food entry and records the change. A new entry gets the transaction's
/// user as creator. The caller checks with `UserTransaction::status` that the id is free or an
/// entry of the user.
pub async fn save(tx: &mut UserTransaction, id: Uuid, fields: &FoodEntryFields) -> Result<FoodEntry, sqlx::Error> {
    let version = tx
        .record_change(EntityType::FoodEntry, id, false)
        .await?
        .ok_or(sqlx::Error::RowNotFound)?;
    let creator_id = tx.user_id();
    let sql = format!(
        "INSERT INTO food_entries
             (id, creator_id, version, food_id, name, amount_grams, eaten_at, energy_kcal, fat, carbohydrates,
              protein, saturated_fat, sugars, fiber, salt)
         VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9, $10, $11, $12, $13, $14, $15)
         ON CONFLICT (id) DO UPDATE SET
             version = EXCLUDED.version,
             food_id = EXCLUDED.food_id,
             name = EXCLUDED.name,
             amount_grams = EXCLUDED.amount_grams,
             eaten_at = EXCLUDED.eaten_at,
             energy_kcal = EXCLUDED.energy_kcal,
             fat = EXCLUDED.fat,
             carbohydrates = EXCLUDED.carbohydrates,
             protein = EXCLUDED.protein,
             saturated_fat = EXCLUDED.saturated_fat,
             sugars = EXCLUDED.sugars,
             fiber = EXCLUDED.fiber,
             salt = EXCLUDED.salt
         RETURNING {ENTRY_COLUMNS}"
    );
    let row: EntryRow = sqlx::query_as(AssertSqlSafe(sql))
        .bind(id)
        .bind(creator_id)
        .bind(version)
        .bind(fields.food_id)
        .bind(&fields.name)
        .bind(fields.amount_grams)
        .bind(fields.eaten_at)
        .bind(fields.energy_kcal)
        .bind(fields.fat)
        .bind(fields.carbohydrates)
        .bind(fields.protein)
        .bind(fields.saturated_fat)
        .bind(fields.sugars)
        .bind(fields.fiber)
        .bind(fields.salt)
        .fetch_one(tx.conn())
        .await?;
    Ok(row.into())
}

/// Deletes a food entry. Its tombstone stays in the change log.
pub async fn remove(tx: &mut UserTransaction, id: Uuid) -> Result<(), sqlx::Error> {
    tx.record_change(EntityType::FoodEntry, id, true)
        .await?
        .ok_or(sqlx::Error::RowNotFound)?;
    sqlx::query("DELETE FROM food_entries WHERE id = $1").bind(id).execute(tx.conn()).await?;
    Ok(())
}

/// The user's entries in `range` after `page.after`, earliest first. Fetches `page.fetch_limit()`
/// items.
pub async fn list(
    pool: &PgPool,
    creator_id: Uuid,
    range: &FoodEntryRange,
    page: &PageRequest<FoodEntrySortKey>,
) -> Result<Vec<FoodEntry>, sqlx::Error> {
    let sql = format!(
        "SELECT {ENTRY_COLUMNS}
         FROM food_entries
         WHERE creator_id = $1
           AND ($2::timestamptz IS NULL OR eaten_at >= $2)
           AND ($3::timestamptz IS NULL OR eaten_at < $3)
           AND ($4::timestamptz IS NULL OR (eaten_at, id) > ($4::timestamptz, $5::uuid))
         ORDER BY eaten_at, id
         LIMIT $6"
    );
    let rows: Vec<EntryRow> = sqlx::query_as(AssertSqlSafe(sql))
        .bind(creator_id)
        .bind(range.from)
        .bind(range.to)
        .bind(page.after.as_ref().map(|after| after.eaten_at))
        .bind(page.after.as_ref().map(|after| after.id))
        .bind(page.fetch_limit())
        .fetch_all(pool)
        .await?;
    Ok(rows.into_iter().map(FoodEntry::from).collect())
}

/// Number of the user's entries in `range`.
pub async fn count(pool: &PgPool, creator_id: Uuid, range: &FoodEntryRange) -> Result<i64, sqlx::Error> {
    sqlx::query_scalar(
        "SELECT COUNT(*) FROM food_entries
         WHERE creator_id = $1
           AND ($2::timestamptz IS NULL OR eaten_at >= $2)
           AND ($3::timestamptz IS NULL OR eaten_at < $3)",
    )
    .bind(creator_id)
    .bind(range.from)
    .bind(range.to)
    .fetch_one(pool)
    .await
}

/// The user's entry with this id; `None` if it doesn't exist or belongs to someone else.
pub async fn get(conn: &mut PgConnection, creator_id: Uuid, id: Uuid) -> Result<Option<FoodEntry>, sqlx::Error> {
    let sql = format!("SELECT {ENTRY_COLUMNS} FROM food_entries WHERE id = $1 AND creator_id = $2");
    let row: Option<EntryRow> = sqlx::query_as(AssertSqlSafe(sql))
        .bind(id)
        .bind(creator_id)
        .fetch_optional(conn)
        .await?;
    Ok(row.map(FoodEntry::from))
}

/// The entries with these ids, by id. The caller makes sure the user may see them.
pub async fn get_many(conn: &mut PgConnection, ids: &[Uuid]) -> Result<HashMap<Uuid, FoodEntry>, sqlx::Error> {
    let sql = format!("SELECT {ENTRY_COLUMNS} FROM food_entries WHERE id = ANY($1)");
    let rows: Vec<EntryRow> = sqlx::query_as(AssertSqlSafe(sql)).bind(ids).fetch_all(conn).await?;
    Ok(rows.into_iter().map(|row| (row.id, FoodEntry::from(row))).collect())
}
