use axum::extract::State;
use sqlx::PgPool;

use crate::error::{ApiError, ErrorResponse};

/// Health check
///
/// Reports whether the server can reach the database.
#[utoipa::path(
    get,
    path = "/health",
    tag = "health",
    security(()),
    responses(
        (status = 200, description = "Database is reachable", body = String, content_type = "text/plain"),
        (status = 503, description = "Database is unreachable", body = ErrorResponse),
    )
)]
pub async fn health(State(pool): State<PgPool>) -> Result<&'static str, ApiError> {
    sqlx::query("SELECT 1")
        .execute(&pool)
        .await
        .map_err(|_| ApiError::DatabaseUnavailable)?;
    Ok("ok")
}
