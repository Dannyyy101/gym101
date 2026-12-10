use std::collections::HashMap;

use chrono::{DateTime, Utc};
use sqlx::{AssertSqlSafe, FromRow, PgConnection, PgPool};
use uuid::Uuid;

use super::model::{TemplateExercise, TemplateSet, WorkoutTemplate, WorkoutTemplateFields, WorkoutTemplateSortKey};
use crate::pagination::PageRequest;
use crate::set_side::SetSide;
use crate::sync::entity_type::EntityType;
use crate::sync::transaction::UserTransaction;

/// Columns selected for a template. Only constants like these may be put into SQL with
/// `format!` (wrapped in `AssertSqlSafe`); values are always bound as parameters.
const TEMPLATE_COLUMNS: &str = "id, name, origin_id, creator_id, version, created_at, updated_at";

/// Columns set by the server, returned after every write.
const SERVER_COLUMNS: &str = "creator_id, version, created_at, updated_at";

#[derive(FromRow)]
struct TemplateRow {
    id: Uuid,
    name: String,
    origin_id: Option<Uuid>,
    #[sqlx(flatten)]
    server: ServerFields,
}

/// Fields of a template that only the server sets.
#[derive(FromRow)]
struct ServerFields {
    creator_id: Uuid,
    version: i64,
    created_at: DateTime<Utc>,
    updated_at: DateTime<Utc>,
}

#[derive(FromRow)]
struct ExerciseRow {
    template_id: Uuid,
    position: i32,
    exercise_id: Uuid,
}

#[derive(FromRow)]
struct SetRow {
    template_id: Uuid,
    exercise_position: i32,
    side: Option<SetSide>,
    reps: Option<i32>,
    weight_kg: Option<f64>,
    duration_seconds: Option<i32>,
    distance_meters: Option<f64>,
    rest_seconds: Option<i32>,
}

/// The sets of all exercises of a template, as one array per column for `UNNEST`.
#[derive(Default)]
struct SetColumns {
    exercise_positions: Vec<i32>,
    positions: Vec<i32>,
    sides: Vec<Option<SetSide>>,
    reps: Vec<Option<i32>>,
    weight_kg: Vec<Option<f64>>,
    duration_seconds: Vec<Option<i32>>,
    distance_meters: Vec<Option<f64>>,
    rest_seconds: Vec<Option<i32>>,
}

/// Creates or replaces a template and records the change. A new template gets the
/// transaction's user as creator. The caller checks with `UserTransaction::status` that the id
/// is free or a template of the user.
pub async fn save(tx: &mut UserTransaction, id: Uuid, fields: &WorkoutTemplateFields) -> Result<WorkoutTemplate, sqlx::Error> {
    let version = tx
        .record_change(EntityType::WorkoutTemplate, id, false)
        .await?
        .ok_or(sqlx::Error::RowNotFound)?;
    let creator_id = tx.user_id();
    let server = upsert_template_row(tx.conn(), creator_id, id, version, &fields.name).await?;
    let origin_id = keep_origin(tx.conn(), id, fields.origin_id).await?;
    delete_exercises(tx.conn(), id).await?;
    insert_exercises(tx.conn(), id, &fields.exercises).await?;
    insert_sets(tx.conn(), id, &fields.exercises).await?;
    Ok(build_template(id, server, WorkoutTemplateFields { origin_id, ..fields.clone() }))
}

/// Deletes a template with its exercises and sets. Its tombstone stays in the change log.
pub async fn remove(tx: &mut UserTransaction, id: Uuid) -> Result<(), sqlx::Error> {
    tx.record_change(EntityType::WorkoutTemplate, id, true)
        .await?
        .ok_or(sqlx::Error::RowNotFound)?;
    sqlx::query("DELETE FROM workout_templates WHERE id = $1").bind(id).execute(tx.conn()).await?;
    Ok(())
}

/// The user's templates after `page.after`, ordered by name and id. Fetches
/// `page.fetch_limit()` items.
pub async fn list(
    pool: &PgPool,
    creator_id: Uuid,
    page: &PageRequest<WorkoutTemplateSortKey>,
) -> Result<Vec<WorkoutTemplate>, sqlx::Error> {
    let mut conn = pool.acquire().await?;
    let rows = select_template_rows(&mut conn, creator_id, page).await?;
    with_exercises(&mut conn, rows).await
}

/// Number of the user's templates.
pub async fn count(pool: &PgPool, creator_id: Uuid) -> Result<i64, sqlx::Error> {
    sqlx::query_scalar("SELECT COUNT(*) FROM workout_templates WHERE creator_id = $1")
        .bind(creator_id)
        .fetch_one(pool)
        .await
}

/// The user's template with this id; `None` if it doesn't exist or belongs to someone else.
pub async fn get(conn: &mut PgConnection, creator_id: Uuid, id: Uuid) -> Result<Option<WorkoutTemplate>, sqlx::Error> {
    let sql = format!("SELECT {TEMPLATE_COLUMNS} FROM workout_templates WHERE id = $1 AND creator_id = $2");
    let rows: Vec<TemplateRow> = sqlx::query_as(AssertSqlSafe(sql))
        .bind(id)
        .bind(creator_id)
        .fetch_all(&mut *conn)
        .await?;
    Ok(with_exercises(conn, rows).await?.pop())
}

/// The templates with these ids, by id. The caller makes sure the user may see them.
pub async fn get_many(conn: &mut PgConnection, ids: &[Uuid]) -> Result<HashMap<Uuid, WorkoutTemplate>, sqlx::Error> {
    let sql = format!("SELECT {TEMPLATE_COLUMNS} FROM workout_templates WHERE id = ANY($1)");
    let rows: Vec<TemplateRow> = sqlx::query_as(AssertSqlSafe(sql)).bind(ids).fetch_all(&mut *conn).await?;
    let templates = with_exercises(conn, rows).await?;
    Ok(templates.into_iter().map(|template| (template.id, template)).collect())
}

async fn upsert_template_row(
    conn: &mut PgConnection,
    creator_id: Uuid,
    id: Uuid,
    version: i64,
    name: &str,
) -> Result<ServerFields, sqlx::Error> {
    let sql = format!(
        "INSERT INTO workout_templates (id, creator_id, name, version)
         VALUES ($1, $2, $3, $4)
         ON CONFLICT (id) DO UPDATE SET name = EXCLUDED.name, version = EXCLUDED.version
         RETURNING {SERVER_COLUMNS}"
    );
    sqlx::query_as(AssertSqlSafe(sql))
        .bind(id)
        .bind(creator_id)
        .bind(name)
        .bind(version)
        .fetch_one(conn)
        .await
}

/// Stores the origin of a copied template unless it has one already, and returns the stored one.
async fn keep_origin(conn: &mut PgConnection, id: Uuid, origin_id: Option<Uuid>) -> Result<Option<Uuid>, sqlx::Error> {
    sqlx::query_scalar("UPDATE workout_templates SET origin_id = COALESCE(origin_id, $2) WHERE id = $1 RETURNING origin_id")
        .bind(id)
        .bind(origin_id)
        .fetch_one(conn)
        .await
}

/// Deletes the exercises of a template; their sets go with them.
async fn delete_exercises(conn: &mut PgConnection, template_id: Uuid) -> Result<(), sqlx::Error> {
    sqlx::query("DELETE FROM workout_template_exercises WHERE template_id = $1")
        .bind(template_id)
        .execute(conn)
        .await?;
    Ok(())
}

async fn insert_exercises(conn: &mut PgConnection, template_id: Uuid, exercises: &[TemplateExercise]) -> Result<(), sqlx::Error> {
    let positions: Vec<i32> = (0..).take(exercises.len()).collect();
    let exercise_ids: Vec<Uuid> = exercises.iter().map(|exercise| exercise.exercise_id).collect();
    sqlx::query(
        "INSERT INTO workout_template_exercises (template_id, position, exercise_id)
         SELECT $1, e.position, e.exercise_id FROM UNNEST($2::int[], $3::uuid[]) AS e (position, exercise_id)",
    )
    .bind(template_id)
    .bind(positions)
    .bind(exercise_ids)
    .execute(conn)
    .await?;
    Ok(())
}

async fn insert_sets(conn: &mut PgConnection, template_id: Uuid, exercises: &[TemplateExercise]) -> Result<(), sqlx::Error> {
    let columns = set_columns(exercises);
    sqlx::query(
        "INSERT INTO workout_template_sets
             (template_id, exercise_position, position, side, reps, weight_kg, duration_seconds, distance_meters,
              rest_seconds)
         SELECT $1, s.*
         FROM UNNEST($2::int[], $3::int[], $4::text[], $5::int[], $6::float8[], $7::int[], $8::float8[], $9::int[])
             AS s (exercise_position, position, side, reps, weight_kg, duration_seconds, distance_meters, rest_seconds)",
    )
    .bind(template_id)
    .bind(columns.exercise_positions)
    .bind(columns.positions)
    .bind(columns.sides)
    .bind(columns.reps)
    .bind(columns.weight_kg)
    .bind(columns.duration_seconds)
    .bind(columns.distance_meters)
    .bind(columns.rest_seconds)
    .execute(conn)
    .await?;
    Ok(())
}

/// Spreads the sets of all exercises into one array per column, with their positions.
fn set_columns(exercises: &[TemplateExercise]) -> SetColumns {
    let mut columns = SetColumns::default();
    for (exercise_position, exercise) in (0..).zip(exercises) {
        for (position, set) in (0..).zip(&exercise.sets) {
            columns.exercise_positions.push(exercise_position);
            columns.positions.push(position);
            columns.sides.push(set.side);
            columns.reps.push(set.reps);
            columns.weight_kg.push(set.weight_kg);
            columns.duration_seconds.push(set.duration_seconds);
            columns.distance_meters.push(set.distance_meters);
            columns.rest_seconds.push(set.rest_seconds);
        }
    }
    columns
}

async fn select_template_rows(
    conn: &mut PgConnection,
    creator_id: Uuid,
    page: &PageRequest<WorkoutTemplateSortKey>,
) -> Result<Vec<TemplateRow>, sqlx::Error> {
    let sql = format!(
        "SELECT {TEMPLATE_COLUMNS}
         FROM workout_templates
         WHERE creator_id = $1 AND ($2::text IS NULL OR (name, id) > ($2::text, $3::uuid))
         ORDER BY name, id
         LIMIT $4"
    );
    sqlx::query_as(AssertSqlSafe(sql))
        .bind(creator_id)
        .bind(page.after.as_ref().map(|after| &after.name))
        .bind(page.after.as_ref().map(|after| after.id))
        .bind(page.fetch_limit())
        .fetch_all(conn)
        .await
}

/// Turns rows into templates, loading the exercises and sets of all of them with two queries.
async fn with_exercises(conn: &mut PgConnection, rows: Vec<TemplateRow>) -> Result<Vec<WorkoutTemplate>, sqlx::Error> {
    let ids: Vec<Uuid> = rows.iter().map(|row| row.id).collect();
    let sets = group_sets(select_sets(conn, &ids).await?);
    let mut exercises = group_exercises(select_exercises(conn, &ids).await?, sets);
    Ok(rows
        .into_iter()
        .map(|row| {
            let fields = WorkoutTemplateFields {
                name: row.name,
                exercises: exercises.remove(&row.id).unwrap_or_default(),
                origin_id: row.origin_id,
            };
            build_template(row.id, row.server, fields)
        })
        .collect())
}

/// Exercises of the given templates, ordered by template and position.
async fn select_exercises(conn: &mut PgConnection, template_ids: &[Uuid]) -> Result<Vec<ExerciseRow>, sqlx::Error> {
    sqlx::query_as(
        "SELECT template_id, position, exercise_id
         FROM workout_template_exercises
         WHERE template_id = ANY($1)
         ORDER BY template_id, position",
    )
    .bind(template_ids)
    .fetch_all(conn)
    .await
}

/// Sets of the given templates, ordered by template, exercise position, and position.
async fn select_sets(conn: &mut PgConnection, template_ids: &[Uuid]) -> Result<Vec<SetRow>, sqlx::Error> {
    sqlx::query_as(
        "SELECT template_id, exercise_position, side, reps, weight_kg, duration_seconds, distance_meters, rest_seconds
         FROM workout_template_sets
         WHERE template_id = ANY($1)
         ORDER BY template_id, exercise_position, position",
    )
    .bind(template_ids)
    .fetch_all(conn)
    .await
}

/// The exercises with their sets, grouped by template id. Keeps the order of the rows.
fn group_exercises(rows: Vec<ExerciseRow>, mut sets: HashMap<(Uuid, i32), Vec<TemplateSet>>) -> HashMap<Uuid, Vec<TemplateExercise>> {
    let mut grouped: HashMap<Uuid, Vec<TemplateExercise>> = HashMap::new();
    for row in rows {
        let exercise_sets = sets.remove(&(row.template_id, row.position)).unwrap_or_default();
        grouped
            .entry(row.template_id)
            .or_default()
            .push(TemplateExercise { exercise_id: row.exercise_id, sets: exercise_sets });
    }
    grouped
}

/// The sets grouped by template id and exercise position. Keeps the order of the rows.
fn group_sets(rows: Vec<SetRow>) -> HashMap<(Uuid, i32), Vec<TemplateSet>> {
    let mut grouped: HashMap<(Uuid, i32), Vec<TemplateSet>> = HashMap::new();
    for row in rows {
        grouped.entry((row.template_id, row.exercise_position)).or_default().push(to_set(&row));
    }
    grouped
}

fn to_set(row: &SetRow) -> TemplateSet {
    TemplateSet {
        side: row.side,
        reps: row.reps,
        weight_kg: row.weight_kg,
        duration_seconds: row.duration_seconds,
        distance_meters: row.distance_meters,
        rest_seconds: row.rest_seconds,
    }
}

fn build_template(id: Uuid, server: ServerFields, fields: WorkoutTemplateFields) -> WorkoutTemplate {
    WorkoutTemplate {
        id,
        creator_id: server.creator_id,
        version: server.version,
        created_at: server.created_at,
        updated_at: server.updated_at,
        fields,
    }
}
