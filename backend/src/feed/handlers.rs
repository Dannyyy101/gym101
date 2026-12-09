use axum::Json;
use axum::extract::State;
use sqlx::PgPool;
use uuid::Uuid;

use super::model::{FeedPost, FeedSortKey, NewReaction};
use super::repository;
use super::validation::canonical_emoji;
use crate::auth::extractor::AuthUser;
use crate::error::{ApiError, ErrorResponse};
use crate::extract::{JsonBody, PathParams, QueryParams};
use crate::pagination::{Page, PageParams};

/// List feed
///
/// Returns one page of the finished workouts of the signed-in user and their friends, newest end
/// first, with their likes and reactions.
#[utoipa::path(
    get,
    path = "/feed",
    tag = "feed",
    params(PageParams),
    responses(
        (status = 200, description = "One page of posts", body = Page<FeedPost>),
        (status = 422, description = "Invalid pagination parameters", body = ErrorResponse),
    )
)]
pub async fn list_feed(
    State(pool): State<PgPool>,
    user: AuthUser,
    QueryParams(params): QueryParams<PageParams>,
) -> Result<Json<Page<FeedPost>>, ApiError> {
    let page = params.validate()?;
    let entries = repository::list_entries(&pool, user.user_id, &page).await?;
    let total = repository::count(&pool, user.user_id).await?;
    let posts = repository::load_posts(&pool, user.user_id, entries).await?;
    Ok(Json(Page::from_fetched(posts, page.limit, total, FeedSortKey::of)))
}

/// Like workout
///
/// Likes a workout in the signed-in user's feed. Liking it again changes nothing.
#[utoipa::path(
    put,
    path = "/feed/{workout_id}/like",
    tag = "feed",
    params(("workout_id" = Uuid, Path, description = "Workout id", example = "5b7e2c9d-1f3a-4d6b-8e2c-7a9f1b3d5e7c")),
    responses(
        (status = 200, description = "The post with the like", body = FeedPost),
        (status = 404, description = "The workout is not in the signed-in user's feed", body = ErrorResponse),
    )
)]
pub async fn like_workout(
    State(pool): State<PgPool>,
    user: AuthUser,
    PathParams(workout_id): PathParams<Uuid>,
) -> Result<Json<FeedPost>, ApiError> {
    ensure_visible(&pool, user.user_id, workout_id).await?;
    repository::like(&pool, user.user_id, workout_id).await?;
    post(&pool, user.user_id, workout_id).await
}

/// Unlike workout
///
/// Removes the signed-in user's like of a workout in their feed, if there is one.
#[utoipa::path(
    delete,
    path = "/feed/{workout_id}/like",
    tag = "feed",
    params(("workout_id" = Uuid, Path, description = "Workout id", example = "5b7e2c9d-1f3a-4d6b-8e2c-7a9f1b3d5e7c")),
    responses(
        (status = 200, description = "The post without the like", body = FeedPost),
        (status = 404, description = "The workout is not in the signed-in user's feed", body = ErrorResponse),
    )
)]
pub async fn unlike_workout(
    State(pool): State<PgPool>,
    user: AuthUser,
    PathParams(workout_id): PathParams<Uuid>,
) -> Result<Json<FeedPost>, ApiError> {
    ensure_visible(&pool, user.user_id, workout_id).await?;
    repository::unlike(&pool, user.user_id, workout_id).await?;
    post(&pool, user.user_id, workout_id).await
}

/// React to workout
///
/// Sets the signed-in user's emoji reaction to a workout in their feed. Replaces their previous
/// reaction.
#[utoipa::path(
    put,
    path = "/feed/{workout_id}/reaction",
    tag = "feed",
    params(("workout_id" = Uuid, Path, description = "Workout id", example = "5b7e2c9d-1f3a-4d6b-8e2c-7a9f1b3d5e7c")),
    request_body = NewReaction,
    responses(
        (status = 200, description = "The post with the reaction", body = FeedPost),
        (status = 404, description = "The workout is not in the signed-in user's feed", body = ErrorResponse),
        (status = 422, description = "The emoji is not exactly one emoji", body = ErrorResponse),
    )
)]
pub async fn react_to_workout(
    State(pool): State<PgPool>,
    user: AuthUser,
    PathParams(workout_id): PathParams<Uuid>,
    JsonBody(new): JsonBody<NewReaction>,
) -> Result<Json<FeedPost>, ApiError> {
    let emoji = canonical_emoji(&new.emoji)?;
    ensure_visible(&pool, user.user_id, workout_id).await?;
    repository::set_reaction(&pool, user.user_id, workout_id, emoji).await?;
    post(&pool, user.user_id, workout_id).await
}

/// Remove reaction
///
/// Removes the signed-in user's emoji reaction to a workout in their feed, if there is one.
#[utoipa::path(
    delete,
    path = "/feed/{workout_id}/reaction",
    tag = "feed",
    params(("workout_id" = Uuid, Path, description = "Workout id", example = "5b7e2c9d-1f3a-4d6b-8e2c-7a9f1b3d5e7c")),
    responses(
        (status = 200, description = "The post without the reaction", body = FeedPost),
        (status = 404, description = "The workout is not in the signed-in user's feed", body = ErrorResponse),
    )
)]
pub async fn remove_reaction(
    State(pool): State<PgPool>,
    user: AuthUser,
    PathParams(workout_id): PathParams<Uuid>,
) -> Result<Json<FeedPost>, ApiError> {
    ensure_visible(&pool, user.user_id, workout_id).await?;
    repository::remove_reaction(&pool, user.user_id, workout_id).await?;
    post(&pool, user.user_id, workout_id).await
}

/// Fails with `404` if the workout is not in the user's feed.
async fn ensure_visible(pool: &PgPool, user_id: Uuid, workout_id: Uuid) -> Result<(), ApiError> {
    repository::find_entry(pool, user_id, workout_id).await?.ok_or(ApiError::NotFound)?;
    Ok(())
}

/// The post of the workout as the user sees it. `404` if it is not (or no longer) in their feed.
async fn post(pool: &PgPool, user_id: Uuid, workout_id: Uuid) -> Result<Json<FeedPost>, ApiError> {
    let entry = repository::find_entry(pool, user_id, workout_id).await?.ok_or(ApiError::NotFound)?;
    let post = repository::load_posts(pool, user_id, vec![entry]).await?.pop().ok_or(ApiError::NotFound)?;
    Ok(Json(post))
}
