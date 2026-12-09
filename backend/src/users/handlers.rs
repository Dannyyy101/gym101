use axum::Json;
use axum::extract::State;
use axum::http::StatusCode;
use sqlx::PgPool;

use super::model::{CurrentUser, NewPicture, NewUsername, UserSortKey, UserSummary};
use super::picture_hosts::PictureHosts;
use super::repository;
use super::validation::{validate_picture_url, validate_search_query, validate_username};
use crate::auth::extractor::AuthUser;
use crate::error::{ApiError, ErrorResponse};
use crate::extract::{JsonBody, QueryParams};
use crate::pagination::{Page, PageParams};

/// Get the signed-in user
///
/// Returns the signed-in user, so a client can tell which records it created and whether they
/// still have to pick a username.
#[utoipa::path(
    get,
    path = "/me",
    tag = "users",
    responses(
        (status = 200, description = "The signed-in user", body = CurrentUser),
    )
)]
pub async fn get_me(State(pool): State<PgPool>, user: AuthUser) -> Result<Json<CurrentUser>, ApiError> {
    let username = repository::username(&pool, user.user_id).await?;
    Ok(Json(CurrentUser { id: user.user_id, username }))
}

/// Pick the username
///
/// Sets the name other users find the signed-in user by. It can only be set once.
#[utoipa::path(
    put,
    path = "/me/username",
    tag = "users",
    request_body = NewUsername,
    responses(
        (status = 200, description = "Username set", body = CurrentUser),
        (status = 403, description = "The user already has a username", body = ErrorResponse),
        (status = 409, description = "Another user has this username", body = ErrorResponse),
        (status = 422, description = "Invalid username", body = ErrorResponse),
    )
)]
pub async fn set_username(
    State(pool): State<PgPool>,
    user: AuthUser,
    JsonBody(new): JsonBody<NewUsername>,
) -> Result<Json<CurrentUser>, ApiError> {
    validate_username(&new.username)?;
    if !repository::set_username(&pool, user.user_id, &new.username).await? {
        return Err(ApiError::Forbidden("username is already set".to_owned()));
    }
    Ok(Json(CurrentUser { id: user.user_id, username: Some(new.username) }))
}

/// Set the profile picture
///
/// Sets the profile picture other users see, replacing the previous one. The app sends the
/// `picture` of the user's sign-in, which comes from Google or the sign-in service.
#[utoipa::path(
    put,
    path = "/me/picture",
    tag = "users",
    request_body = NewPicture,
    responses(
        (status = 204, description = "Profile picture set"),
        (status = 422, description = "Not an https URL of a Google or sign-in profile picture", body = ErrorResponse),
    )
)]
pub async fn set_picture(
    State(pool): State<PgPool>,
    State(hosts): State<PictureHosts>,
    user: AuthUser,
    JsonBody(new): JsonBody<NewPicture>,
) -> Result<StatusCode, ApiError> {
    validate_picture_url(&new.picture_url, &hosts)?;
    repository::set_picture_url(&pool, user.user_id, &new.picture_url).await?;
    Ok(StatusCode::NO_CONTENT)
}

/// Query parameters of the user search.
#[derive(serde::Deserialize, utoipa::IntoParams)]
#[into_params(parameter_in = Query)]
pub struct SearchParams {
    /// The start of the username, 2 to 20 lowercase letters, digits or underscores.
    #[param(example = "dan")]
    pub query: String,
}

/// Search users
///
/// Returns the users whose username starts with the query, ordered by username. The signed-in
/// user is not part of the result.
#[utoipa::path(
    get,
    path = "/users",
    tag = "users",
    params(SearchParams, PageParams),
    responses(
        (status = 200, description = "One page of users", body = Page<UserSummary>),
        (status = 422, description = "Invalid query or pagination parameters", body = ErrorResponse),
    )
)]
pub async fn search_users(
    State(pool): State<PgPool>,
    user: AuthUser,
    QueryParams(search): QueryParams<SearchParams>,
    QueryParams(params): QueryParams<PageParams>,
) -> Result<Json<Page<UserSummary>>, ApiError> {
    validate_search_query(&search.query)?;
    let page = params.validate()?;
    let items = repository::search(&pool, user.user_id, &search.query, &page).await?;
    let total = repository::count_search(&pool, user.user_id, &search.query).await?;
    Ok(Json(Page::from_fetched(items, page.limit, total, UserSortKey::of)))
}
