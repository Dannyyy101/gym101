use std::collections::HashMap;

use chrono::{DateTime, Utc};
use sqlx::{AssertSqlSafe, FromRow, PgConnection, PgPool};
use uuid::Uuid;

use super::endurance::{EnduranceLocation, EnduranceSport, WorkoutEndurance};
use super::model::{Workout, WorkoutExercise, WorkoutFields, WorkoutSet, WorkoutSortKey};
use crate::pagination::PageRequest;
use crate::set_side::SetSide;
use crate::sync::entity_type::EntityType;
use crate::sync::transaction::UserTransaction;

/// Columns selected for a workout. Only constants like these may be put into SQL with
/// `format!` (wrapped in `AssertSqlSafe`); values are always bound as parameters.
const WORKOUT_COLUMNS: &str = "id, template_id, name, started_at, ended_at, endurance_sport, endurance_location, \
     endurance_duration_seconds, endurance_distance_meters, creator_id, version, created_at, updated_at";

/// Columns set by the server, returned after every write.
const SERVER_COLUMNS: &str = "creator_id, version, created_at, updated_at";

#[derive(FromRow)]
struct WorkoutRow {
    id: Uuid,
    template_id: Option<Uuid>,
    name: String,
    started_at: DateTime<Utc>,
    ended_at: DateTime<Utc>,
    #[sqlx(flatten)]
    endurance: EnduranceColumns,
    #[sqlx(flatten)]
    server: ServerFields,
}

/// The endurance part of a workout; all empty for a strength workout.
#[derive(FromRow)]
struct EnduranceColumns {
    endurance_sport: Option<EnduranceSport>,
    endurance_location: Option<EnduranceLocation>,
    endurance_duration_seconds: Option<i32>,
    endurance_distance_meters: Option<f64>,
}

/// Fields of a workout that only the server sets.
#[derive(FromRow)]
struct ServerFields {
    creator_id: Uuid,
    version: i64,
    created_at: DateTime<Utc>,
    updated_at: DateTime<Utc>,
}

#[derive(FromRow)]
struct ExerciseRow {
    workout_id: Uuid,
    position: i32,
    exercise_id: Uuid,
}

#[derive(FromRow)]
struct SetRow {
    workout_id: Uuid,
    exercise_position: i32,
    side: Option<SetSide>,
    reps: Option<i32>,
    weight_kg: Option<f64>,
    duration_seconds: Option<i32>,
    distance_meters: Option<f64>,
}

/// The sets of all exercises of a workout, as one array per column for `UNNEST`.
#[derive(Default)]
struct SetColumns {
    exercise_positions: Vec<i32>,
    positions: Vec<i32>,
    sides: Vec<Option<SetSide>>,
    reps: Vec<Option<i32>>,
    weight_kg: Vec<Option<f64>>,
    duration_seconds: Vec<Option<i32>>,
    distance_meters: Vec<Option<f64>>,
}

/// Creates or replaces a workout and records the change. A new workout gets the transaction's
/// user as creator. The caller checks with `UserTransaction::status` that the id is free or a
/// workout of the user.
pub async fn save(tx: &mut UserTransaction, id: Uuid, fields: &WorkoutFields) -> Result<Workout, sqlx::Error> {
    let version = tx
        .record_change(EntityType::Workout, id, false)
        .await?
        .ok_or(sqlx::Error::RowNotFound)?;
    let creator_id = tx.user_id();
    let server = upsert_workout_row(tx.conn(), creator_id, id, version, fields).await?;
    delete_exercises(tx.conn(), id).await?;
    insert_exercises(tx.conn(), id, &fields.exercises).await?;
    insert_sets(tx.conn(), id, &fields.exercises).await?;
    Ok(build_workout(id, server, fields.clone()))
}

/// Deletes a workout with its exercises and sets. Its tombstone stays in the change log.
pub async fn remove(tx: &mut UserTransaction, id: Uuid) -> Result<(), sqlx::Error> {
    tx.record_change(EntityType::Workout, id, true)
        .await?
        .ok_or(sqlx::Error::RowNotFound)?;
    sqlx::query("DELETE FROM workouts WHERE id = $1").bind(id).execute(tx.conn()).await?;
    Ok(())
}

/// The user's workouts after `page.after`, newest start first. Fetches `page.fetch_limit()`
/// items.
pub async fn list(pool: &PgPool, creator_id: Uuid, page: &PageRequest<WorkoutSortKey>) -> Result<Vec<Workout>, sqlx::Error> {
    let mut conn = pool.acquire().await?;
    let rows = select_workout_rows(&mut conn, creator_id, page).await?;
    with_exercises(&mut conn, rows).await
}

/// Number of the user's workouts.
pub async fn count(pool: &PgPool, creator_id: Uuid) -> Result<i64, sqlx::Error> {
    sqlx::query_scalar("SELECT COUNT(*) FROM workouts WHERE creator_id = $1")
        .bind(creator_id)
        .fetch_one(pool)
        .await
}

/// The user's workout with this id; `None` if it doesn't exist or belongs to someone else.
pub async fn get(conn: &mut PgConnection, creator_id: Uuid, id: Uuid) -> Result<Option<Workout>, sqlx::Error> {
    let sql = format!("SELECT {WORKOUT_COLUMNS} FROM workouts WHERE id = $1 AND creator_id = $2");
    let rows: Vec<WorkoutRow> = sqlx::query_as(AssertSqlSafe(sql))
        .bind(id)
        .bind(creator_id)
        .fetch_all(&mut *conn)
        .await?;
    Ok(with_exercises(conn, rows).await?.pop())
}

/// The workouts with these ids, by id. The caller makes sure the user may see them.
pub async fn get_many(conn: &mut PgConnection, ids: &[Uuid]) -> Result<HashMap<Uuid, Workout>, sqlx::Error> {
    let sql = format!("SELECT {WORKOUT_COLUMNS} FROM workouts WHERE id = ANY($1)");
    let rows: Vec<WorkoutRow> = sqlx::query_as(AssertSqlSafe(sql)).bind(ids).fetch_all(&mut *conn).await?;
    let workouts = with_exercises(conn, rows).await?;
    Ok(workouts.into_iter().map(|workout| (workout.id, workout)).collect())
}

async fn upsert_workout_row(
    conn: &mut PgConnection,
    creator_id: Uuid,
    id: Uuid,
    version: i64,
    fields: &WorkoutFields,
) -> Result<ServerFields, sqlx::Error> {
    let sql = format!(
        "INSERT INTO workouts (id, creator_id, template_id, name, started_at, ended_at, version,
             endurance_sport, endurance_location, endurance_duration_seconds, endurance_distance_meters)
         VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9, $10, $11)
         ON CONFLICT (id) DO UPDATE SET
             template_id = EXCLUDED.template_id,
             name = EXCLUDED.name,
             started_at = EXCLUDED.started_at,
             ended_at = EXCLUDED.ended_at,
             version = EXCLUDED.version,
             endurance_sport = EXCLUDED.endurance_sport,
             endurance_location = EXCLUDED.endurance_location,
             endurance_duration_seconds = EXCLUDED.endurance_duration_seconds,
             endurance_distance_meters = EXCLUDED.endurance_distance_meters
         RETURNING {SERVER_COLUMNS}"
    );
    sqlx::query_as(AssertSqlSafe(sql))
        .bind(id)
        .bind(creator_id)
        .bind(fields.template_id)
        .bind(&fields.name)
        .bind(fields.started_at)
        .bind(fields.ended_at)
        .bind(version)
        .bind(fields.endurance.as_ref().map(|endurance| endurance.sport))
        .bind(fields.endurance.as_ref().and_then(|endurance| endurance.location))
        .bind(fields.endurance.as_ref().map(|endurance| endurance.duration_seconds))
        .bind(fields.endurance.as_ref().and_then(|endurance| endurance.distance_meters))
        .fetch_one(conn)
        .await
}

/// Deletes the exercises of a workout; their sets go with them.
async fn delete_exercises(conn: &mut PgConnection, workout_id: Uuid) -> Result<(), sqlx::Error> {
    sqlx::query("DELETE FROM workout_exercises WHERE workout_id = $1")
        .bind(workout_id)
        .execute(conn)
        .await?;
    Ok(())
}

async fn insert_exercises(conn: &mut PgConnection, workout_id: Uuid, exercises: &[WorkoutExercise]) -> Result<(), sqlx::Error> {
    let positions: Vec<i32> = (0..).take(exercises.len()).collect();
    let exercise_ids: Vec<Uuid> = exercises.iter().map(|exercise| exercise.exercise_id).collect();
    sqlx::query(
        "INSERT INTO workout_exercises (workout_id, position, exercise_id)
         SELECT $1, e.position, e.exercise_id FROM UNNEST($2::int[], $3::uuid[]) AS e (position, exercise_id)",
    )
    .bind(workout_id)
    .bind(positions)
    .bind(exercise_ids)
    .execute(conn)
    .await?;
    Ok(())
}

async fn insert_sets(conn: &mut PgConnection, workout_id: Uuid, exercises: &[WorkoutExercise]) -> Result<(), sqlx::Error> {
    let columns = set_columns(exercises);
    sqlx::query(
        "INSERT INTO workout_sets
             (workout_id, exercise_position, position, side, reps, weight_kg, duration_seconds, distance_meters)
         SELECT $1, s.* FROM UNNEST($2::int[], $3::int[], $4::text[], $5::int[], $6::float8[], $7::int[], $8::float8[])
             AS s (exercise_position, position, side, reps, weight_kg, duration_seconds, distance_meters)",
    )
    .bind(workout_id)
    .bind(columns.exercise_positions)
    .bind(columns.positions)
    .bind(columns.sides)
    .bind(columns.reps)
    .bind(columns.weight_kg)
    .bind(columns.duration_seconds)
    .bind(columns.distance_meters)
    .execute(conn)
    .await?;
    Ok(())
}

/// Spreads the sets of all exercises into one array per column, with their positions.
fn set_columns(exercises: &[WorkoutExercise]) -> SetColumns {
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
        }
    }
    columns
}

async fn select_workout_rows(
    conn: &mut PgConnection,
    creator_id: Uuid,
    page: &PageRequest<WorkoutSortKey>,
) -> Result<Vec<WorkoutRow>, sqlx::Error> {
    let sql = format!(
        "SELECT {WORKOUT_COLUMNS}
         FROM workouts
         WHERE creator_id = $1 AND ($2::timestamptz IS NULL OR (started_at, id) < ($2::timestamptz, $3::uuid))
         ORDER BY started_at DESC, id DESC
         LIMIT $4"
    );
    sqlx::query_as(AssertSqlSafe(sql))
        .bind(creator_id)
        .bind(page.after.as_ref().map(|after| after.started_at))
        .bind(page.after.as_ref().map(|after| after.id))
        .bind(page.fetch_limit())
        .fetch_all(conn)
        .await
}

/// Turns rows into workouts, loading the exercises and sets of all of them with two queries.
async fn with_exercises(conn: &mut PgConnection, rows: Vec<WorkoutRow>) -> Result<Vec<Workout>, sqlx::Error> {
    let ids: Vec<Uuid> = rows.iter().map(|row| row.id).collect();
    let sets = group_sets(select_sets(conn, &ids).await?);
    let mut exercises = group_exercises(select_exercises(conn, &ids).await?, sets);
    Ok(rows
        .into_iter()
        .map(|row| {
            let fields = WorkoutFields {
                template_id: row.template_id,
                name: row.name,
                started_at: row.started_at,
                ended_at: row.ended_at,
                exercises: exercises.remove(&row.id).unwrap_or_default(),
                endurance: to_endurance(row.endurance),
            };
            build_workout(row.id, row.server, fields)
        })
        .collect())
}

/// Exercises of the given workouts, ordered by workout and position.
async fn select_exercises(conn: &mut PgConnection, workout_ids: &[Uuid]) -> Result<Vec<ExerciseRow>, sqlx::Error> {
    sqlx::query_as(
        "SELECT workout_id, position, exercise_id
         FROM workout_exercises
         WHERE workout_id = ANY($1)
         ORDER BY workout_id, position",
    )
    .bind(workout_ids)
    .fetch_all(conn)
    .await
}

/// Sets of the given workouts, ordered by workout, exercise position, and position.
async fn select_sets(conn: &mut PgConnection, workout_ids: &[Uuid]) -> Result<Vec<SetRow>, sqlx::Error> {
    sqlx::query_as(
        "SELECT workout_id, exercise_position, side, reps, weight_kg, duration_seconds, distance_meters
         FROM workout_sets
         WHERE workout_id = ANY($1)
         ORDER BY workout_id, exercise_position, position",
    )
    .bind(workout_ids)
    .fetch_all(conn)
    .await
}

/// The exercises with their sets, grouped by workout id. Keeps the order of the rows.
fn group_exercises(rows: Vec<ExerciseRow>, mut sets: HashMap<(Uuid, i32), Vec<WorkoutSet>>) -> HashMap<Uuid, Vec<WorkoutExercise>> {
    let mut grouped: HashMap<Uuid, Vec<WorkoutExercise>> = HashMap::new();
    for row in rows {
        let exercise_sets = sets.remove(&(row.workout_id, row.position)).unwrap_or_default();
        grouped
            .entry(row.workout_id)
            .or_default()
            .push(WorkoutExercise { exercise_id: row.exercise_id, sets: exercise_sets });
    }
    grouped
}

/// The sets grouped by workout id and exercise position. Keeps the order of the rows.
fn group_sets(rows: Vec<SetRow>) -> HashMap<(Uuid, i32), Vec<WorkoutSet>> {
    let mut grouped: HashMap<(Uuid, i32), Vec<WorkoutSet>> = HashMap::new();
    for row in rows {
        grouped.entry((row.workout_id, row.exercise_position)).or_default().push(to_set(&row));
    }
    grouped
}

/// The endurance part, `None` for a strength workout.
fn to_endurance(columns: EnduranceColumns) -> Option<WorkoutEndurance> {
    Some(WorkoutEndurance {
        sport: columns.endurance_sport?,
        location: columns.endurance_location,
        duration_seconds: columns.endurance_duration_seconds?,
        distance_meters: columns.endurance_distance_meters,
    })
}

fn to_set(row: &SetRow) -> WorkoutSet {
    WorkoutSet {
        side: row.side,
        reps: row.reps,
        weight_kg: row.weight_kg,
        duration_seconds: row.duration_seconds,
        distance_meters: row.distance_meters,
    }
}

fn build_workout(id: Uuid, server: ServerFields, fields: WorkoutFields) -> Workout {
    Workout {
        id,
        creator_id: server.creator_id,
        version: server.version,
        created_at: server.created_at,
        updated_at: server.updated_at,
        fields,
    }
}
