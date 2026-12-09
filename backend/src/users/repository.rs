use sqlx::PgPool;
use uuid::Uuid;

use super::model::{UserSortKey, UserSummary};
use crate::pagination::PageRequest;

/// The id of the user with this Zitadel user id, creating the user the first time.
pub async fn ensure(pool: &PgPool, zitadel_user_id: &str) -> Result<Uuid, sqlx::Error> {
    if let Some(id) = find(pool, zitadel_user_id).await? {
        return Ok(id);
    }
    if let Some(id) = insert(pool, zitadel_user_id).await? {
        return Ok(id);
    }
    // Another request created the user at the same moment.
    find(pool, zitadel_user_id).await?.ok_or(sqlx::Error::RowNotFound)
}

async fn find(pool: &PgPool, zitadel_user_id: &str) -> Result<Option<Uuid>, sqlx::Error> {
    sqlx::query_scalar("SELECT id FROM users WHERE zitadel_user_id = $1")
        .bind(zitadel_user_id)
        .fetch_optional(pool)
        .await
}

/// Inserts the user. `None` if a user with this Zitadel user id already exists.
async fn insert(pool: &PgPool, zitadel_user_id: &str) -> Result<Option<Uuid>, sqlx::Error> {
    sqlx::query_scalar(
        "INSERT INTO users (zitadel_user_id) VALUES ($1)
         ON CONFLICT (zitadel_user_id) DO NOTHING
         RETURNING id",
    )
    .bind(zitadel_user_id)
    .fetch_optional(pool)
    .await
}

/// The user's username, `None` until they have picked one.
pub async fn username(pool: &PgPool, user_id: Uuid) -> Result<Option<String>, sqlx::Error> {
    sqlx::query_scalar("SELECT username FROM users WHERE id = $1")
        .bind(user_id)
        .fetch_one(pool)
        .await
}

/// Sets the username if the user has none yet. `false` if they already have one. Fails with a
/// unique violation if another user has the name.
pub async fn set_username(pool: &PgPool, user_id: Uuid, username: &str) -> Result<bool, sqlx::Error> {
    let result = sqlx::query("UPDATE users SET username = $2 WHERE id = $1 AND username IS NULL")
        .bind(user_id)
        .bind(username)
        .execute(pool)
        .await?;
    Ok(result.rows_affected() == 1)
}

/// Sets the user's profile picture URL, replacing the previous one.
pub async fn set_picture_url(pool: &PgPool, user_id: Uuid, picture_url: &str) -> Result<(), sqlx::Error> {
    sqlx::query("UPDATE users SET picture_url = $2 WHERE id = $1")
        .bind(user_id)
        .bind(picture_url)
        .execute(pool)
        .await?;
    Ok(())
}

/// Other users whose username starts with `prefix`, after `page.after`, ordered by username.
/// Fetches `page.fetch_limit()` items.
pub async fn search(
    pool: &PgPool,
    user_id: Uuid,
    prefix: &str,
    page: &PageRequest<UserSortKey>,
) -> Result<Vec<UserSummary>, sqlx::Error> {
    sqlx::query_as(
        "SELECT id, username, picture_url
         FROM users
         WHERE starts_with(username, $2) AND id <> $1 AND ($3::text IS NULL OR username > $3)
         ORDER BY username
         LIMIT $4",
    )
    .bind(user_id)
    .bind(prefix)
    .bind(page.after.as_ref().map(|after| after.username.as_str()))
    .bind(page.fetch_limit())
    .fetch_all(pool)
    .await
}

/// Number of other users whose username starts with `prefix`.
pub async fn count_search(pool: &PgPool, user_id: Uuid, prefix: &str) -> Result<i64, sqlx::Error> {
    sqlx::query_scalar("SELECT COUNT(*) FROM users WHERE starts_with(username, $2) AND id <> $1")
        .bind(user_id)
        .bind(prefix)
        .fetch_one(pool)
        .await
}
