use std::collections::HashMap;

use chrono::{DateTime, NaiveDate, Utc};
use sqlx::types::Json;
use sqlx::{AssertSqlSafe, FromRow, PgConnection};
use uuid::Uuid;

use super::model::{OccurrenceException, PlannedTraining, PlannedTrainingFields};
use super::recurrence::Recurrence;
use crate::sync::entity_type::EntityType;
use crate::sync::transaction::UserTransaction;

/// Columns of a planned training. Only constants like these may be put into SQL with `format!`
/// (wrapped in `AssertSqlSafe`); values are always bound as parameters.
const COLUMNS: &str =
    "id, creator_id, template_id, date, recurrence, exceptions, continues_id, version, created_at, updated_at";

#[derive(FromRow)]
struct PlannedTrainingRow {
    id: Uuid,
    creator_id: Uuid,
    template_id: Uuid,
    date: NaiveDate,
    recurrence: Option<Json<Recurrence>>,
    exceptions: Json<Vec<OccurrenceException>>,
    continues_id: Option<Uuid>,
    version: i64,
    created_at: DateTime<Utc>,
    updated_at: DateTime<Utc>,
}

impl From<PlannedTrainingRow> for PlannedTraining {
    fn from(row: PlannedTrainingRow) -> Self {
        let fields = PlannedTrainingFields {
            template_id: row.template_id,
            date: row.date,
            recurrence: row.recurrence.map(|recurrence| recurrence.0),
            exceptions: row.exceptions.0,
            continues_id: row.continues_id,
        };
        PlannedTraining {
            id: row.id,
            creator_id: row.creator_id,
            version: row.version,
            created_at: row.created_at,
            updated_at: row.updated_at,
            fields,
        }
    }
}

/// Creates or replaces a planned training and records the change. The caller checks with
/// `UserTransaction::status` that the id is free or a planned training of the user.
pub async fn save(tx: &mut UserTransaction, id: Uuid, fields: &PlannedTrainingFields) -> Result<PlannedTraining, sqlx::Error> {
    let version = tx
        .record_change(EntityType::PlannedTraining, id, false)
        .await?
        .ok_or(sqlx::Error::RowNotFound)?;
    let creator_id = tx.user_id();
    upsert_row(tx.conn(), creator_id, id, version, fields).await
}

/// Deletes a planned training with its invitations. Its tombstone stays in the change log.
pub async fn remove(tx: &mut UserTransaction, id: Uuid) -> Result<(), sqlx::Error> {
    tx.record_change(EntityType::PlannedTraining, id, true)
        .await?
        .ok_or(sqlx::Error::RowNotFound)?;
    sqlx::query("DELETE FROM planned_trainings WHERE id = $1").bind(id).execute(tx.conn()).await?;
    Ok(())
}

/// The planned trainings with these ids, by id. The caller makes sure the user may see them.
pub async fn get_many(conn: &mut PgConnection, ids: &[Uuid]) -> Result<HashMap<Uuid, PlannedTraining>, sqlx::Error> {
    let sql = format!("SELECT {COLUMNS} FROM planned_trainings WHERE id = ANY($1)");
    let rows: Vec<PlannedTrainingRow> = sqlx::query_as(AssertSqlSafe(sql)).bind(ids).fetch_all(conn).await?;
    Ok(rows.into_iter().map(|row| (row.id, row.into())).collect())
}

async fn upsert_row(
    conn: &mut PgConnection,
    creator_id: Uuid,
    id: Uuid,
    version: i64,
    fields: &PlannedTrainingFields,
) -> Result<PlannedTraining, sqlx::Error> {
    let sql = format!(
        "INSERT INTO planned_trainings (id, creator_id, template_id, date, recurrence, exceptions, continues_id, version)
         VALUES ($1, $2, $3, $4, $5, $6, $7, $8)
         ON CONFLICT (id) DO UPDATE
             SET template_id = EXCLUDED.template_id, date = EXCLUDED.date, recurrence = EXCLUDED.recurrence,
                 exceptions = EXCLUDED.exceptions, continues_id = EXCLUDED.continues_id, version = EXCLUDED.version
         RETURNING {COLUMNS}"
    );
    let row: PlannedTrainingRow = sqlx::query_as(AssertSqlSafe(sql))
        .bind(id)
        .bind(creator_id)
        .bind(fields.template_id)
        .bind(fields.date)
        .bind(fields.recurrence.as_ref().map(Json))
        .bind(Json(&fields.exceptions))
        .bind(fields.continues_id)
        .bind(version)
        .fetch_one(conn)
        .await?;
    Ok(row.into())
}
