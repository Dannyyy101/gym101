use serde::Serialize;
use sqlx::{FromRow, PgPool};
use utoipa::ToSchema;
use uuid::Uuid;

use super::cursor::Cursor;
use super::entity_type::EntityType;
use super::params::ChangesRequest;
use super::registry;
use super::scope::ScopeKind;
use crate::exercises::model::Exercise;
use crate::food_entries::model::FoodEntry;
use crate::planned_trainings::model::PlannedTraining;
use crate::workout_templates::model::WorkoutTemplate;
use crate::workouts::model::Workout;

/// One changed record. Exactly one record field matching `entity_type` is set, unless the record
/// was deleted.
#[derive(Serialize, ToSchema)]
pub struct FeedItem {
    #[schema(schema_with = crate::openapi::open_enum::<EntityType>)]
    pub entity_type: EntityType,
    pub id: Uuid,
    /// Version of this change. Increases with every change.
    pub version: i64,
    /// Whether the record was deleted. Then no record field is set.
    pub deleted: bool,
    /// The exercise, if `entity_type` is `exercise` and it isn't deleted.
    #[schema(nullable = false)]
    #[serde(skip_serializing_if = "Option::is_none")]
    pub exercise: Option<Exercise>,
    /// The workout template, if `entity_type` is `workout_template` and it isn't deleted.
    #[schema(nullable = false)]
    #[serde(skip_serializing_if = "Option::is_none")]
    pub workout_template: Option<WorkoutTemplate>,
    /// The workout, if `entity_type` is `workout` and it isn't deleted.
    #[schema(nullable = false)]
    #[serde(skip_serializing_if = "Option::is_none")]
    pub workout: Option<Workout>,
    /// The tracked food, if `entity_type` is `food_entry` and it isn't deleted.
    #[schema(nullable = false)]
    #[serde(skip_serializing_if = "Option::is_none")]
    pub food_entry: Option<FoodEntry>,
    /// The planned training, if `entity_type` is `planned_training` and it isn't deleted.
    #[schema(nullable = false)]
    #[serde(skip_serializing_if = "Option::is_none")]
    pub planned_training: Option<PlannedTraining>,
}

/// One batch of the changes the user can see, in version order.
#[derive(Serialize, ToSchema)]
pub struct FeedPage {
    pub items: Vec<FeedItem>,
    /// Position to send as `cursor` in the next request. Opaque to clients.
    pub next_cursor: String,
    /// Whether more changes are waiting. If `true`, request again right away.
    pub has_more: bool,
}

#[derive(FromRow)]
struct ChangeRow {
    scope: String,
    entity_type: String,
    entity_id: Uuid,
    version: i64,
    deleted: bool,
}

/// The changes in the user's scopes after `request.cursor`, with their records.
pub async fn page(pool: &PgPool, user_id: Uuid, request: &ChangesRequest) -> Result<FeedPage, sqlx::Error> {
    let mut rows = select_changes(pool, user_id, request).await?;
    let has_more = rows.len() as i64 > request.limit;
    rows.truncate(request.limit as usize);
    let next_cursor = next_cursor(&request.cursor, user_id, &rows).to_text();
    let items = registry::attach_records(pool, known_items(rows)).await?;
    Ok(FeedPage { items, next_cursor, has_more })
}

/// The cursor moved past the returned rows, per scope.
fn next_cursor(cursor: &Cursor, user_id: Uuid, rows: &[ChangeRow]) -> Cursor {
    let mut next = cursor.clone();
    for row in rows {
        if let Some(kind) = ScopeKind::ALL.into_iter().find(|kind| kind.key(user_id) == row.scope) {
            next.advance(kind, row.version);
        }
    }
    next
}

/// Ids of the items of one type that are not deleted.
pub fn live_ids(items: &[FeedItem], entity_type: EntityType) -> Vec<Uuid> {
    items
        .iter()
        .filter(|item| item.entity_type == entity_type && !item.deleted)
        .map(|item| item.id)
        .collect()
}

/// Feed items without records. Changes of types this server version doesn't know are left out;
/// `next_cursor` still moves past them.
fn known_items(rows: Vec<ChangeRow>) -> Vec<FeedItem> {
    rows.into_iter()
        .filter_map(|row| {
            let entity_type = EntityType::parse(&row.entity_type)?;
            Some(FeedItem {
                entity_type,
                id: row.entity_id,
                version: row.version,
                deleted: row.deleted,
                exercise: None,
                workout_template: None,
                workout: None,
                food_entry: None,
                planned_training: None,
            })
        })
        .collect()
}

/// Changes after the cursor's position in each of the user's scopes. Within a scope the rows
/// are a gapless continuation, because the scope's writes commit in version order.
async fn select_changes(pool: &PgPool, user_id: Uuid, request: &ChangesRequest) -> Result<Vec<ChangeRow>, sqlx::Error> {
    let scopes: Vec<String> = ScopeKind::ALL.iter().map(|kind| kind.key(user_id)).collect();
    let positions: Vec<i64> = ScopeKind::ALL.iter().map(|kind| request.cursor.position(*kind)).collect();
    sqlx::query_as(
        "SELECT c.scope, c.entity_type, c.entity_id, c.version, c.deleted
         FROM sync_changes c
         JOIN unnest($1::text[], $2::bigint[]) AS p (scope, since) ON c.scope = p.scope AND c.version > p.since
         ORDER BY c.version
         LIMIT $3",
    )
    .bind(scopes)
    .bind(positions)
    .bind(request.fetch_limit())
    .fetch_all(pool)
    .await
}
