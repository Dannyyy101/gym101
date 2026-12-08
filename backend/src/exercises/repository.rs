use std::collections::HashMap;

use chrono::{DateTime, Utc};
use sqlx::{AssertSqlSafe, FromRow, PgConnection, PgPool};
use uuid::Uuid;

use super::model::{BodyPart, BodyPartLoad, Equipment, Exercise, ExerciseFields, ExerciseSortKey, TrackingType};
use crate::pagination::PageRequest;
use crate::sync::entity_type::EntityType;
use crate::sync::transaction::UserTransaction;

/// Columns selected for an exercise. Only constants like these may be put into SQL
/// with `format!` (wrapped in `AssertSqlSafe`); values are always bound as parameters.
const EXERCISE_COLUMNS: &str = "id, name, description, category_id, tracking_type, equipment, unilateral,
    instructions, creator_id, version, created_at, updated_at";

/// Columns set by the server, returned after every write.
const SERVER_COLUMNS: &str = "creator_id, version, created_at, updated_at";

#[derive(FromRow)]
struct ExerciseRow {
    id: Uuid,
    name: String,
    description: Option<String>,
    category_id: Uuid,
    tracking_type: TrackingType,
    equipment: Equipment,
    unilateral: bool,
    instructions: Option<String>,
    #[sqlx(flatten)]
    server: ServerFields,
}

/// Fields of an exercise that only the server sets.
#[derive(FromRow)]
struct ServerFields {
    creator_id: Option<Uuid>,
    version: i64,
    created_at: DateTime<Utc>,
    updated_at: DateTime<Utc>,
}

#[derive(FromRow)]
struct BodyPartRow {
    exercise_id: Uuid,
    body_part: BodyPart,
    intensity: i16,
}

/// Creates or replaces an exercise and records the change. A new exercise gets the
/// transaction's user as creator. The caller checks with `UserTransaction::status` that the id
/// is free or an existing exercise.
pub async fn save(tx: &mut UserTransaction, id: Uuid, fields: &ExerciseFields) -> Result<Exercise, sqlx::Error> {
    let version = tx
        .record_change(EntityType::Exercise, id, false)
        .await?
        .ok_or(sqlx::Error::RowNotFound)?;
    let creator_id = tx.user_id();
    let server = upsert_exercise_row(tx.conn(), creator_id, id, version, fields).await?;
    delete_body_parts(tx.conn(), id).await?;
    insert_body_parts(tx.conn(), id, &fields.body_parts).await?;
    Ok(build_exercise(id, server, fields.clone()))
}

/// Deletes an exercise. Its tombstone stays in the change log.
pub async fn remove(tx: &mut UserTransaction, id: Uuid) -> Result<(), sqlx::Error> {
    tx.record_change(EntityType::Exercise, id, true)
        .await?
        .ok_or(sqlx::Error::RowNotFound)?;
    delete_body_parts(tx.conn(), id).await?;
    sqlx::query("DELETE FROM exercises WHERE id = $1").bind(id).execute(tx.conn()).await?;
    Ok(())
}

/// The exercises after `page.after`, ordered by name and id. Fetches `page.fetch_limit()`
/// items.
pub async fn list(pool: &PgPool, page: &PageRequest<ExerciseSortKey>) -> Result<Vec<Exercise>, sqlx::Error> {
    let mut conn = pool.acquire().await?;
    let rows = select_exercise_rows(&mut conn, page).await?;
    with_body_parts(&mut conn, rows).await
}

/// Number of exercises.
pub async fn count(pool: &PgPool) -> Result<i64, sqlx::Error> {
    sqlx::query_scalar("SELECT COUNT(*) FROM exercises").fetch_one(pool).await
}

/// The exercise with this id.
pub async fn get(conn: &mut PgConnection, id: Uuid) -> Result<Option<Exercise>, sqlx::Error> {
    Ok(get_many(conn, &[id]).await?.remove(&id))
}

/// The exercises with these ids, by id.
pub async fn get_many(conn: &mut PgConnection, ids: &[Uuid]) -> Result<HashMap<Uuid, Exercise>, sqlx::Error> {
    let sql = format!("SELECT {EXERCISE_COLUMNS} FROM exercises WHERE id = ANY($1)");
    let rows: Vec<ExerciseRow> = sqlx::query_as(AssertSqlSafe(sql)).bind(ids).fetch_all(&mut *conn).await?;
    let exercises = with_body_parts(conn, rows).await?;
    Ok(exercises.into_iter().map(|exercise| (exercise.id, exercise)).collect())
}

/// Who created the exercise with this id; `None` if it doesn't exist or has no creator.
pub async fn creator_id(conn: &mut PgConnection, id: Uuid) -> Result<Option<Uuid>, sqlx::Error> {
    let creator: Option<Option<Uuid>> = sqlx::query_scalar("SELECT creator_id FROM exercises WHERE id = $1")
        .bind(id)
        .fetch_optional(conn)
        .await?;
    Ok(creator.flatten())
}

async fn upsert_exercise_row(
    conn: &mut PgConnection,
    creator_id: Uuid,
    id: Uuid,
    version: i64,
    fields: &ExerciseFields,
) -> Result<ServerFields, sqlx::Error> {
    let sql = format!(
        "INSERT INTO exercises (id, creator_id, name, description, category_id, tracking_type, equipment,
                                unilateral, instructions, version)
         VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9, $10)
         ON CONFLICT (id) DO UPDATE
             SET name = EXCLUDED.name, description = EXCLUDED.description, category_id = EXCLUDED.category_id,
                 tracking_type = EXCLUDED.tracking_type, equipment = EXCLUDED.equipment,
                 unilateral = EXCLUDED.unilateral, instructions = EXCLUDED.instructions, version = EXCLUDED.version
         RETURNING {SERVER_COLUMNS}"
    );
    sqlx::query_as(AssertSqlSafe(sql))
        .bind(id)
        .bind(creator_id)
        .bind(&fields.name)
        .bind(&fields.description)
        .bind(fields.category_id)
        .bind(fields.tracking_type)
        .bind(fields.equipment)
        .bind(fields.unilateral)
        .bind(&fields.instructions)
        .bind(version)
        .fetch_one(conn)
        .await
}

async fn insert_body_parts(conn: &mut PgConnection, exercise_id: Uuid, loads: &[BodyPartLoad]) -> Result<(), sqlx::Error> {
    for load in loads {
        sqlx::query("INSERT INTO exercise_body_parts (exercise_id, body_part, intensity) VALUES ($1, $2, $3)")
            .bind(exercise_id)
            .bind(load.body_part)
            .bind(load.intensity)
            .execute(&mut *conn)
            .await?;
    }
    Ok(())
}

async fn delete_body_parts(conn: &mut PgConnection, exercise_id: Uuid) -> Result<(), sqlx::Error> {
    sqlx::query("DELETE FROM exercise_body_parts WHERE exercise_id = $1")
        .bind(exercise_id)
        .execute(conn)
        .await?;
    Ok(())
}

async fn select_exercise_rows(
    conn: &mut PgConnection,
    page: &PageRequest<ExerciseSortKey>,
) -> Result<Vec<ExerciseRow>, sqlx::Error> {
    let sql = format!(
        "SELECT {EXERCISE_COLUMNS}
         FROM exercises
         WHERE ($1::text IS NULL OR (name, id) > ($1::text, $2::uuid))
         ORDER BY name, id
         LIMIT $3"
    );
    sqlx::query_as(AssertSqlSafe(sql))
        .bind(page.after.as_ref().map(|after| &after.name))
        .bind(page.after.as_ref().map(|after| after.id))
        .bind(page.fetch_limit())
        .fetch_all(conn)
        .await
}

/// Turns rows into exercises, loading the body parts of all of them with one query.
async fn with_body_parts(conn: &mut PgConnection, rows: Vec<ExerciseRow>) -> Result<Vec<Exercise>, sqlx::Error> {
    let ids: Vec<Uuid> = rows.iter().map(|row| row.id).collect();
    let mut body_parts = select_body_parts(conn, &ids).await?;
    Ok(rows
        .into_iter()
        .map(|row| {
            let loads = body_parts.remove(&row.id).unwrap_or_default();
            to_exercise(row, loads)
        })
        .collect())
}

/// Body parts of the given exercises, grouped by exercise id, strongest first.
async fn select_body_parts(conn: &mut PgConnection, exercise_ids: &[Uuid]) -> Result<HashMap<Uuid, Vec<BodyPartLoad>>, sqlx::Error> {
    let rows: Vec<BodyPartRow> = sqlx::query_as(
        "SELECT exercise_id, body_part, intensity
         FROM exercise_body_parts
         WHERE exercise_id = ANY($1)
         ORDER BY intensity DESC, body_part",
    )
    .bind(exercise_ids)
    .fetch_all(conn)
    .await?;
    Ok(group_by_exercise(rows))
}

fn group_by_exercise(rows: Vec<BodyPartRow>) -> HashMap<Uuid, Vec<BodyPartLoad>> {
    let mut grouped: HashMap<Uuid, Vec<BodyPartLoad>> = HashMap::new();
    for row in rows {
        grouped
            .entry(row.exercise_id)
            .or_default()
            .push(BodyPartLoad { body_part: row.body_part, intensity: row.intensity });
    }
    grouped
}

fn to_exercise(row: ExerciseRow, body_parts: Vec<BodyPartLoad>) -> Exercise {
    let fields = ExerciseFields {
        name: row.name,
        description: row.description,
        category_id: row.category_id,
        tracking_type: row.tracking_type,
        equipment: row.equipment,
        unilateral: row.unilateral,
        body_parts,
        instructions: row.instructions,
    };
    build_exercise(row.id, row.server, fields)
}

fn build_exercise(id: Uuid, server: ServerFields, fields: ExerciseFields) -> Exercise {
    Exercise {
        id,
        creator_id: server.creator_id,
        version: server.version,
        created_at: server.created_at,
        updated_at: server.updated_at,
        fields,
    }
}
