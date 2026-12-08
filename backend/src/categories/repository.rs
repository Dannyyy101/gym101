use sqlx::{PgExecutor, PgPool};
use uuid::Uuid;

use super::model::Category;

/// Returns all categories that are not deleted, ordered by name.
pub async fn list(pool: &PgPool) -> Result<Vec<Category>, sqlx::Error> {
    sqlx::query_as(
        "SELECT id, version, created_at, updated_at, name
         FROM categories
         WHERE deleted_at IS NULL
         ORDER BY name",
    )
    .fetch_all(pool)
    .await
}

/// Whether a category with the given id exists and is not deleted.
pub async fn exists<'e>(executor: impl PgExecutor<'e>, id: Uuid) -> Result<bool, sqlx::Error> {
    sqlx::query_scalar("SELECT EXISTS (SELECT 1 FROM categories WHERE id = $1 AND deleted_at IS NULL)")
        .bind(id)
        .fetch_one(executor)
        .await
}
