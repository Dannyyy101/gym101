use std::collections::HashMap;

use chrono::{DateTime, Utc};
use sqlx::{AssertSqlSafe, FromRow, PgConnection, PgPool};
use uuid::Uuid;

use super::model::{BodyPart, BodyPartLoad, Equipment, Exercise, ExerciseFields, ExerciseSortKey, NewExercise, TrackingType};
use crate::pagination::PageRequest;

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

/// Inserts a new exercise with its body parts.
pub async fn insert(pool: &PgPool, new: &NewExercise) -> Result<Exercise, sqlx::Error> {
    let mut tx = pool.begin().await?;
    let server = insert_exercise_row(&mut tx, new).await?;
    insert_body_parts(&mut tx, new.id, &new.fields.body_parts).await?;
    tx.commit().await?;
    Ok(build_exercise(new.id, server, new.fields.clone()))
}

/// Returns the exercises that are not deleted and come after `page.after`, ordered by name
/// and id. Fetches `page.fetch_limit()` items.
pub async fn list(pool: &PgPool, page: &PageRequest<ExerciseSortKey>) -> Result<Vec<Exercise>, sqlx::Error> {
    let rows = select_exercise_rows(pool, page).await?;
    let ids: Vec<Uuid> = rows.iter().map(|row| row.id).collect();
    let mut body_parts = select_body_parts(pool, &ids).await?;
    Ok(rows
        .into_iter()
        .map(|row| {
            let loads = body_parts.remove(&row.id).unwrap_or_default();
            to_exercise(row, loads)
        })
        .collect())
}

/// Number of exercises that are not deleted.
pub async fn count(pool: &PgPool) -> Result<i64, sqlx::Error> {
    sqlx::query_scalar("SELECT COUNT(*) FROM exercises WHERE deleted_at IS NULL")
        .fetch_one(pool)
        .await
}

/// Returns the exercise with the given id, unless it doesn't exist or is deleted.
pub async fn get(pool: &PgPool, id: Uuid) -> Result<Option<Exercise>, sqlx::Error> {
    let Some(row) = select_exercise_row(pool, id).await? else {
        return Ok(None);
    };
    let mut body_parts = select_body_parts(pool, &[id]).await?;
    let loads = body_parts.remove(&id).unwrap_or_default();
    Ok(Some(to_exercise(row, loads)))
}

/// Replaces the fields of an exercise. Returns `None` if it doesn't exist or is deleted.
pub async fn update(pool: &PgPool, id: Uuid, fields: &ExerciseFields) -> Result<Option<Exercise>, sqlx::Error> {
    let mut tx = pool.begin().await?;
    let Some(server) = update_exercise_row(&mut tx, id, fields).await? else {
        return Ok(None);
    };
    delete_body_parts(&mut tx, id).await?;
    insert_body_parts(&mut tx, id, &fields.body_parts).await?;
    tx.commit().await?;
    Ok(Some(build_exercise(id, server, fields.clone())))
}

/// Marks an exercise as deleted. Returns `false` if it doesn't exist or is already deleted.
pub async fn soft_delete(pool: &PgPool, id: Uuid) -> Result<bool, sqlx::Error> {
    let result = sqlx::query(
        "UPDATE exercises
         SET deleted_at = now(), version = nextval('change_version_seq')
         WHERE id = $1 AND deleted_at IS NULL",
    )
    .bind(id)
    .execute(pool)
    .await?;
    Ok(result.rows_affected() > 0)
}

async fn insert_exercise_row(conn: &mut PgConnection, new: &NewExercise) -> Result<ServerFields, sqlx::Error> {
    let sql = format!(
        "INSERT INTO exercises (id, name, description, category_id, tracking_type, equipment, unilateral,
                                instructions)
         VALUES ($1, $2, $3, $4, $5, $6, $7, $8)
         RETURNING {SERVER_COLUMNS}"
    );
    sqlx::query_as(AssertSqlSafe(sql))
        .bind(new.id)
        .bind(&new.fields.name)
        .bind(&new.fields.description)
        .bind(new.fields.category_id)
        .bind(new.fields.tracking_type)
        .bind(new.fields.equipment)
        .bind(new.fields.unilateral)
        .bind(&new.fields.instructions)
        .fetch_one(conn)
        .await
}

async fn update_exercise_row(conn: &mut PgConnection, id: Uuid, fields: &ExerciseFields) -> Result<Option<ServerFields>, sqlx::Error> {
    let sql = format!(
        "UPDATE exercises
         SET name = $2, description = $3, category_id = $4, tracking_type = $5, equipment = $6,
             unilateral = $7, instructions = $8,
             version = nextval('change_version_seq')
         WHERE id = $1 AND deleted_at IS NULL
         RETURNING {SERVER_COLUMNS}"
    );
    sqlx::query_as(AssertSqlSafe(sql))
        .bind(id)
        .bind(&fields.name)
        .bind(&fields.description)
        .bind(fields.category_id)
        .bind(fields.tracking_type)
        .bind(fields.equipment)
        .bind(fields.unilateral)
        .bind(&fields.instructions)
        .fetch_optional(conn)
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

async fn select_exercise_rows(pool: &PgPool, page: &PageRequest<ExerciseSortKey>) -> Result<Vec<ExerciseRow>, sqlx::Error> {
    let sql = format!(
        "SELECT {EXERCISE_COLUMNS}
         FROM exercises
         WHERE deleted_at IS NULL
           AND ($1::text IS NULL OR (name, id) > ($1::text, $2::uuid))
         ORDER BY name, id
         LIMIT $3"
    );
    sqlx::query_as(AssertSqlSafe(sql))
        .bind(page.after.as_ref().map(|after| &after.name))
        .bind(page.after.as_ref().map(|after| after.id))
        .bind(page.fetch_limit())
        .fetch_all(pool)
        .await
}

async fn select_exercise_row(pool: &PgPool, id: Uuid) -> Result<Option<ExerciseRow>, sqlx::Error> {
    let sql = format!(
        "SELECT {EXERCISE_COLUMNS}
         FROM exercises
         WHERE id = $1 AND deleted_at IS NULL"
    );
    sqlx::query_as(AssertSqlSafe(sql)).bind(id).fetch_optional(pool).await
}

/// Body parts of the given exercises, grouped by exercise id, strongest first.
async fn select_body_parts(pool: &PgPool, exercise_ids: &[Uuid]) -> Result<HashMap<Uuid, Vec<BodyPartLoad>>, sqlx::Error> {
    let rows: Vec<BodyPartRow> = sqlx::query_as(
        "SELECT exercise_id, body_part, intensity
         FROM exercise_body_parts
         WHERE exercise_id = ANY($1)
         ORDER BY intensity DESC, body_part",
    )
    .bind(exercise_ids)
    .fetch_all(pool)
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
