use axum::Json;
use axum::extract::State;
use sqlx::PgPool;

use super::model::Category;
use super::repository;
use crate::auth::extractor::AuthUser;
use crate::error::ApiError;

/// List categories
///
/// Returns all categories, ordered by name.
#[utoipa::path(
    get,
    path = "/categories",
    tag = "categories",
    responses(
        (status = 200, description = "All categories", body = Vec<Category>),
    )
)]
pub async fn list_categories(State(pool): State<PgPool>, _user: AuthUser) -> Result<Json<Vec<Category>>, ApiError> {
    Ok(Json(repository::list(&pool).await?))
}
