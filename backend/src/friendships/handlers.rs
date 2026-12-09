use axum::Json;
use axum::extract::State;
use axum::http::StatusCode;
use sqlx::PgPool;
use uuid::Uuid;

use super::model::{Friend, FriendRequest, FriendRequestSortKey, FriendSortKey, NewFriendRequest};
use super::repository::{self, Direction};
use crate::auth::extractor::AuthUser;
use crate::error::{ApiError, ErrorResponse};
use crate::extract::{JsonBody, PathParams, QueryParams};
use crate::pagination::{Page, PageParams};

/// Send friend request
///
/// Sends a friend request to another user. Both users need a username. Fails if the two users
/// already have a request or friendship, no matter who sent it.
#[utoipa::path(
    post,
    path = "/friend-requests",
    tag = "friends",
    request_body = NewFriendRequest,
    responses(
        (status = 201, description = "Request sent", body = FriendRequest),
        (status = 403, description = "The signed-in user has no username yet", body = ErrorResponse),
        (status = 404, description = "No user with a username has this id", body = ErrorResponse),
        (status = 409, description = "The two users already have a request or friendship", body = ErrorResponse),
        (status = 422, description = "The user is the signed-in user", body = ErrorResponse),
    )
)]
pub async fn send_friend_request(
    State(pool): State<PgPool>,
    user: AuthUser,
    JsonBody(new): JsonBody<NewFriendRequest>,
) -> Result<(StatusCode, Json<FriendRequest>), ApiError> {
    if new.user_id == user.user_id {
        return Err(ApiError::Invalid("you can't send a friend request to yourself".to_owned()));
    }
    if !repository::has_username(&pool, user.user_id).await? {
        return Err(ApiError::Forbidden("pick a username before adding friends".to_owned()));
    }
    if !repository::is_findable(&pool, new.user_id).await? {
        return Err(ApiError::NotFound);
    }
    let id = repository::create_request(&pool, user.user_id, new.user_id).await?;
    let request = repository::get_request(&pool, user.user_id, id).await?.ok_or(ApiError::Internal)?;
    Ok((StatusCode::CREATED, Json(request)))
}

/// List incoming friend requests
///
/// Returns one page of the pending requests other users sent to the signed-in user, newest
/// first.
#[utoipa::path(
    get,
    path = "/friend-requests/incoming",
    tag = "friends",
    params(PageParams),
    responses(
        (status = 200, description = "One page of requests", body = Page<FriendRequest>),
        (status = 422, description = "Invalid pagination parameters", body = ErrorResponse),
    )
)]
pub async fn list_incoming_requests(
    State(pool): State<PgPool>,
    user: AuthUser,
    QueryParams(params): QueryParams<PageParams>,
) -> Result<Json<Page<FriendRequest>>, ApiError> {
    list_requests(&pool, user.user_id, Direction::Incoming, params).await
}

/// List outgoing friend requests
///
/// Returns one page of the pending requests the signed-in user sent, newest first.
#[utoipa::path(
    get,
    path = "/friend-requests/outgoing",
    tag = "friends",
    params(PageParams),
    responses(
        (status = 200, description = "One page of requests", body = Page<FriendRequest>),
        (status = 422, description = "Invalid pagination parameters", body = ErrorResponse),
    )
)]
pub async fn list_outgoing_requests(
    State(pool): State<PgPool>,
    user: AuthUser,
    QueryParams(params): QueryParams<PageParams>,
) -> Result<Json<Page<FriendRequest>>, ApiError> {
    list_requests(&pool, user.user_id, Direction::Outgoing, params).await
}

async fn list_requests(
    pool: &PgPool,
    user_id: Uuid,
    direction: Direction,
    params: PageParams,
) -> Result<Json<Page<FriendRequest>>, ApiError> {
    let page = params.validate()?;
    let items = repository::list_requests(pool, user_id, direction, &page).await?;
    let total = repository::count_requests(pool, user_id, direction).await?;
    Ok(Json(Page::from_fetched(items, page.limit, total, FriendRequestSortKey::of)))
}

/// Accept friend request
///
/// Accepts a request another user sent to the signed-in user. The two become friends.
#[utoipa::path(
    post,
    path = "/friend-requests/{id}/accept",
    tag = "friends",
    params(("id" = Uuid, Path, description = "Friend request id", example = "3fa85f64-5717-4562-b3fc-2c963f66afa6")),
    responses(
        (status = 200, description = "The new friend", body = Friend),
        (status = 404, description = "No pending request with this id was sent to the signed-in user", body = ErrorResponse),
    )
)]
pub async fn accept_friend_request(
    State(pool): State<PgPool>,
    user: AuthUser,
    PathParams(id): PathParams<Uuid>,
) -> Result<Json<Friend>, ApiError> {
    if !repository::accept_request(&pool, user.user_id, id).await? {
        return Err(ApiError::NotFound);
    }
    let friend = repository::get_friend_of_request(&pool, user.user_id, id).await?.ok_or(ApiError::Internal)?;
    Ok(Json(friend))
}

/// Decline or cancel friend request
///
/// Deletes a pending request: the receiver declines it, the sender cancels it. Afterwards
/// either of them can send a new request.
#[utoipa::path(
    delete,
    path = "/friend-requests/{id}",
    tag = "friends",
    params(("id" = Uuid, Path, description = "Friend request id", example = "3fa85f64-5717-4562-b3fc-2c963f66afa6")),
    responses(
        (status = 204, description = "Request deleted"),
        (status = 404, description = "No pending request with this id involves the signed-in user", body = ErrorResponse),
    )
)]
pub async fn delete_friend_request(
    State(pool): State<PgPool>,
    user: AuthUser,
    PathParams(id): PathParams<Uuid>,
) -> Result<StatusCode, ApiError> {
    if !repository::delete_request(&pool, user.user_id, id).await? {
        return Err(ApiError::NotFound);
    }
    Ok(StatusCode::NO_CONTENT)
}

/// List friends
///
/// Returns one page of the signed-in user's friends, ordered by username.
#[utoipa::path(
    get,
    path = "/friends",
    tag = "friends",
    params(PageParams),
    responses(
        (status = 200, description = "One page of friends", body = Page<Friend>),
        (status = 422, description = "Invalid pagination parameters", body = ErrorResponse),
    )
)]
pub async fn list_friends(
    State(pool): State<PgPool>,
    user: AuthUser,
    QueryParams(params): QueryParams<PageParams>,
) -> Result<Json<Page<Friend>>, ApiError> {
    let page = params.validate()?;
    let items = repository::list_friends(&pool, user.user_id, &page).await?;
    let total = repository::count_friends(&pool, user.user_id).await?;
    Ok(Json(Page::from_fetched(items, page.limit, total, FriendSortKey::of)))
}

/// Remove friend
///
/// Ends the friendship with a user. Either of the two friends can do this.
#[utoipa::path(
    delete,
    path = "/friends/{user_id}",
    tag = "friends",
    params(("user_id" = Uuid, Path, description = "Id of the friend", example = "3fa85f64-5717-4562-b3fc-2c963f66afa6")),
    responses(
        (status = 204, description = "Friendship ended"),
        (status = 404, description = "The user is not a friend of the signed-in user", body = ErrorResponse),
    )
)]
pub async fn delete_friend(
    State(pool): State<PgPool>,
    user: AuthUser,
    PathParams(friend_id): PathParams<Uuid>,
) -> Result<StatusCode, ApiError> {
    if !repository::delete_friend(&pool, user.user_id, friend_id).await? {
        return Err(ApiError::NotFound);
    }
    Ok(StatusCode::NO_CONTENT)
}
