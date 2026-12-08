use sqlx::PgPool;
use uuid::Uuid;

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
