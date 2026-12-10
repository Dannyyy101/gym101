use std::collections::HashMap;

use sqlx::{FromRow, PgConnection, PgPool};
use uuid::Uuid;

use super::model::{InvitationStatus, Invitee, InviteeSortKey, ReceivedInvitation, ReceivedInvitationSortKey};
use crate::pagination::PageRequest;
use crate::planned_trainings;
use crate::planned_trainings::model::PlannedTraining;
use crate::users::model::UserSummary;
use crate::workout_templates;
use crate::workout_templates::model::WorkoutTemplate;

#[derive(FromRow)]
struct ReceivedRow {
    planned_training_id: Uuid,
    status: InvitationStatus,
    host_id: Uuid,
    username: String,
    picture_url: Option<String>,
}

/// The invitations the user can see: from a current friend, to a training whose template still
/// exists. `$1` is the user.
const VISIBLE_INVITATIONS: &str = "
    FROM planned_training_invitations i
    JOIN planned_trainings p ON p.id = i.planned_training_id
    JOIN workout_templates t ON t.id = p.template_id AND t.creator_id = p.creator_id
    JOIN users u ON u.id = p.creator_id
    JOIN friendships f ON f.status = 'accepted'
        AND LEAST(f.requester_id, f.addressee_id) = LEAST(i.user_id, p.creator_id)
        AND GREATEST(f.requester_id, f.addressee_id) = GREATEST(i.user_id, p.creator_id)
    WHERE i.user_id = $1";

/// Whether the planned training exists and belongs to the user.
pub async fn is_owner(pool: &PgPool, user_id: Uuid, planned_training_id: Uuid) -> Result<bool, sqlx::Error> {
    sqlx::query_scalar("SELECT EXISTS (SELECT 1 FROM planned_trainings WHERE id = $1 AND creator_id = $2)")
        .bind(planned_training_id)
        .bind(user_id)
        .fetch_one(pool)
        .await
}

/// Whether the two users are friends.
pub async fn are_friends(pool: &PgPool, user_id: Uuid, other_id: Uuid) -> Result<bool, sqlx::Error> {
    sqlx::query_scalar(
        "SELECT EXISTS (SELECT 1 FROM friendships
         WHERE status = 'accepted'
           AND ((requester_id = $1 AND addressee_id = $2) OR (requester_id = $2 AND addressee_id = $1)))",
    )
    .bind(user_id)
    .bind(other_id)
    .fetch_one(pool)
    .await
}

/// Invites a user. Inviting someone again keeps their answer.
pub async fn invite(pool: &PgPool, planned_training_id: Uuid, user_id: Uuid) -> Result<(), sqlx::Error> {
    sqlx::query(
        "INSERT INTO planned_training_invitations (planned_training_id, user_id) VALUES ($1, $2)
         ON CONFLICT (planned_training_id, user_id) DO NOTHING",
    )
    .bind(planned_training_id)
    .bind(user_id)
    .execute(pool)
    .await?;
    Ok(())
}

/// Withdraws an invitation. `false` if the user wasn't invited.
pub async fn withdraw(pool: &PgPool, planned_training_id: Uuid, user_id: Uuid) -> Result<bool, sqlx::Error> {
    let result = sqlx::query("DELETE FROM planned_training_invitations WHERE planned_training_id = $1 AND user_id = $2")
        .bind(planned_training_id)
        .bind(user_id)
        .execute(pool)
        .await?;
    Ok(result.rows_affected() == 1)
}

/// Copies the invitations and answers of one of the owner's planned trainings to another one.
pub async fn copy(conn: &mut PgConnection, owner_id: Uuid, from_id: Uuid, to_id: Uuid) -> Result<(), sqlx::Error> {
    sqlx::query(
        "INSERT INTO planned_training_invitations (planned_training_id, user_id, status)
         SELECT $3, i.user_id, i.status
         FROM planned_training_invitations i
         JOIN planned_trainings p ON p.id = i.planned_training_id
         WHERE p.id = $2 AND p.creator_id = $1
         ON CONFLICT (planned_training_id, user_id) DO NOTHING",
    )
    .bind(owner_id)
    .bind(from_id)
    .bind(to_id)
    .execute(conn)
    .await?;
    Ok(())
}

/// The invitee of a planned training. `None` if the user isn't invited.
pub async fn get_invitee(pool: &PgPool, planned_training_id: Uuid, user_id: Uuid) -> Result<Option<Invitee>, sqlx::Error> {
    sqlx::query_as(
        "SELECT u.id, u.username, u.picture_url, i.status
         FROM planned_training_invitations i
         JOIN users u ON u.id = i.user_id
         WHERE i.planned_training_id = $1 AND i.user_id = $2",
    )
    .bind(planned_training_id)
    .bind(user_id)
    .fetch_optional(pool)
    .await
}

/// The invitees of a planned training after `page.after`, ordered by username. Fetches
/// `page.fetch_limit()` items.
pub async fn list_invitees(
    pool: &PgPool,
    planned_training_id: Uuid,
    page: &PageRequest<InviteeSortKey>,
) -> Result<Vec<Invitee>, sqlx::Error> {
    sqlx::query_as(
        "SELECT u.id, u.username, u.picture_url, i.status
         FROM planned_training_invitations i
         JOIN users u ON u.id = i.user_id
         WHERE i.planned_training_id = $1 AND ($2::text IS NULL OR u.username > $2)
         ORDER BY u.username
         LIMIT $3",
    )
    .bind(planned_training_id)
    .bind(page.after.as_ref().map(|after| after.username.as_str()))
    .bind(page.fetch_limit())
    .fetch_all(pool)
    .await
}

/// Number of invitees of a planned training.
pub async fn count_invitees(pool: &PgPool, planned_training_id: Uuid) -> Result<i64, sqlx::Error> {
    sqlx::query_scalar("SELECT COUNT(*) FROM planned_training_invitations WHERE planned_training_id = $1")
        .bind(planned_training_id)
        .fetch_one(pool)
        .await
}

/// Stores the user's answer. `false` if the user can't see such an invitation.
pub async fn respond(
    pool: &PgPool,
    user_id: Uuid,
    planned_training_id: Uuid,
    status: InvitationStatus,
) -> Result<bool, sqlx::Error> {
    if get_received(pool, user_id, planned_training_id).await?.is_none() {
        return Ok(false);
    }
    sqlx::query("UPDATE planned_training_invitations SET status = $3 WHERE planned_training_id = $2 AND user_id = $1")
        .bind(user_id)
        .bind(planned_training_id)
        .bind(status)
        .execute(pool)
        .await?;
    Ok(true)
}

/// The invitation to one planned training; `None` if the user can't see it.
pub async fn get_received(
    pool: &PgPool,
    user_id: Uuid,
    planned_training_id: Uuid,
) -> Result<Option<ReceivedInvitation>, sqlx::Error> {
    let sql = format!(
        "SELECT p.id AS planned_training_id, i.status, u.id AS host_id, u.username, u.picture_url
         {VISIBLE_INVITATIONS} AND p.id = $2"
    );
    let rows: Vec<ReceivedRow> = sqlx::query_as(sqlx::AssertSqlSafe(sql))
        .bind(user_id)
        .bind(planned_training_id)
        .fetch_all(pool)
        .await?;
    Ok(with_trainings(pool, rows).await?.pop())
}

/// The user's invitations after `page.after`. Fetches `page.fetch_limit()` items.
pub async fn list_received(
    pool: &PgPool,
    user_id: Uuid,
    page: &PageRequest<ReceivedInvitationSortKey>,
) -> Result<Vec<ReceivedInvitation>, sqlx::Error> {
    let sql = format!(
        "SELECT p.id AS planned_training_id, i.status, u.id AS host_id, u.username, u.picture_url
         {VISIBLE_INVITATIONS} AND ($2::uuid IS NULL OR p.id > $2)
         ORDER BY p.id
         LIMIT $3"
    );
    let rows: Vec<ReceivedRow> = sqlx::query_as(sqlx::AssertSqlSafe(sql))
        .bind(user_id)
        .bind(page.after.as_ref().map(|after| after.planned_training_id))
        .bind(page.fetch_limit())
        .fetch_all(pool)
        .await?;
    with_trainings(pool, rows).await
}

/// Number of invitations the user can see.
pub async fn count_received(pool: &PgPool, user_id: Uuid) -> Result<i64, sqlx::Error> {
    let sql = format!("SELECT COUNT(*) {VISIBLE_INVITATIONS}");
    sqlx::query_scalar(sqlx::AssertSqlSafe(sql)).bind(user_id).fetch_one(pool).await
}

/// Turns rows into invitations, loading the planned trainings and templates of all of them.
async fn with_trainings(pool: &PgPool, rows: Vec<ReceivedRow>) -> Result<Vec<ReceivedInvitation>, sqlx::Error> {
    let mut conn = pool.acquire().await?;
    let ids: Vec<Uuid> = rows.iter().map(|row| row.planned_training_id).collect();
    let mut trainings = planned_trainings::repository::get_many(&mut conn, &ids).await?;
    let template_ids = template_ids(trainings.values());
    let templates = workout_templates::repository::get_many(&mut conn, &template_ids).await?;
    Ok(rows
        .into_iter()
        .filter_map(|row| {
            let training = trainings.remove(&row.planned_training_id)?;
            build_invitation(row, training, &templates)
        })
        .collect())
}

/// The templates of the trainings and of their replaced occurrences.
fn template_ids<'a>(trainings: impl Iterator<Item = &'a PlannedTraining>) -> Vec<Uuid> {
    trainings
        .flat_map(|training| {
            let replaced = replacement_template_ids(training);
            std::iter::once(training.fields.template_id).chain(replaced)
        })
        .collect()
}

fn replacement_template_ids(training: &PlannedTraining) -> impl Iterator<Item = Uuid> {
    training
        .fields
        .exceptions
        .iter()
        .filter_map(|exception| exception.replacement.as_ref().map(|replacement| replacement.template_id))
}

/// Only the owner's templates are shared with the invitee.
fn build_invitation(
    row: ReceivedRow,
    training: PlannedTraining,
    templates: &HashMap<Uuid, WorkoutTemplate>,
) -> Option<ReceivedInvitation> {
    let owned = |id: Uuid| templates.get(&id).filter(|template| template.creator_id == row.host_id).cloned();
    let template = owned(training.fields.template_id)?;
    let mut replacement_ids: Vec<Uuid> = replacement_template_ids(&training).filter(|id| *id != template.id).collect();
    replacement_ids.sort();
    replacement_ids.dedup();
    let replacement_templates = replacement_ids.into_iter().filter_map(owned).collect();
    let host = UserSummary { id: row.host_id, username: row.username, picture_url: row.picture_url };
    Some(ReceivedInvitation { host, status: row.status, planned_training: training, template, replacement_templates })
}
