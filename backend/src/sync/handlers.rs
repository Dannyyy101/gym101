use axum::Json;
use axum::extract::State;
use sqlx::PgPool;

use super::feed::{self, FeedPage};
use super::params::ChangesParams;
use super::push::{self, PushRequest, PushResponse};
use crate::auth::extractor::AuthUser;
use crate::error::{ApiError, ErrorResponse};
use crate::extract::{JsonBody, QueryParams};

/// Changes
///
/// Returns the changes the signed-in user can see (their own records and shared ones) after a
/// cursor, of all record types and including deletions, in version order.
#[utoipa::path(
    get,
    path = "/sync/changes",
    tag = "sync",
    params(ChangesParams),
    responses(
        (status = 200, description = "One batch of changes", body = FeedPage),
        (status = 422, description = "Invalid parameters", body = ErrorResponse),
    )
)]
pub async fn sync_changes(
    State(pool): State<PgPool>,
    user: AuthUser,
    QueryParams(params): QueryParams<ChangesParams>,
) -> Result<Json<FeedPage>, ApiError> {
    let request = params.validate()?;
    Ok(Json(feed::page(&pool, user.user_id, &request).await?))
}

/// Push changes
///
/// Applies up to 500 changes made on a device, in order, and returns one result per change.
#[utoipa::path(
    post,
    path = "/sync/push",
    tag = "sync",
    request_body = PushRequest,
    responses(
        (status = 200, description = "One result per change", body = PushResponse),
        (status = 422, description = "Too many changes or unreadable body", body = ErrorResponse),
    )
)]
pub async fn push_changes(
    State(pool): State<PgPool>,
    user: AuthUser,
    JsonBody(request): JsonBody<PushRequest>,
) -> Result<Json<PushResponse>, ApiError> {
    Ok(Json(push::push(&pool, user.user_id, &request).await?))
}
