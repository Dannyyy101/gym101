use axum::Json;
use axum::extract::State;
use axum::http::StatusCode;
use sqlx::PgPool;
use uuid::Uuid;

use super::model::{
    InvitationResponse, InvitationStatus, Invitee, InviteeSortKey, ReceivedInvitation, ReceivedInvitationSortKey,
};
use super::repository;
use crate::auth::extractor::AuthUser;
use crate::error::{ApiError, ErrorResponse};
use crate::extract::{JsonBody, PathParams, QueryParams};
use crate::pagination::{Page, PageParams};

/// Invite friend
///
/// Invites a friend to one of the signed-in user's planned trainings, for a series to all of its
/// occurrences. Inviting someone again keeps their answer.
#[utoipa::path(
    put,
    path = "/planned-trainings/{id}/invitations/{user_id}",
    tag = "training-invitations",
    params(
        ("id" = Uuid, Path, description = "Planned training id", example = "6a0d7c1e-2f4b-4c8a-9b3d-5e7f1a2c4d6e"),
        ("user_id" = Uuid, Path, description = "Id of the friend", example = "3fa85f64-5717-4562-b3fc-2c963f66afa6"),
    ),
    responses(
        (status = 200, description = "The invited friend", body = Invitee),
        (status = 403, description = "The user is not a friend of the signed-in user", body = ErrorResponse),
        (status = 404, description = "Planned training not found", body = ErrorResponse),
    )
)]
pub async fn invite_friend(
    State(pool): State<PgPool>,
    user: AuthUser,
    PathParams((id, friend_id)): PathParams<(Uuid, Uuid)>,
) -> Result<Json<Invitee>, ApiError> {
    ensure_owner(&pool, user.user_id, id).await?;
    if !repository::are_friends(&pool, user.user_id, friend_id).await? {
        return Err(ApiError::Forbidden("only friends can be invited".to_owned()));
    }
    repository::invite(&pool, id, friend_id).await?;
    let invitee = repository::get_invitee(&pool, id, friend_id).await?.ok_or(ApiError::Internal)?;
    Ok(Json(invitee))
}

/// Withdraw invitation
///
/// Removes an invited friend from one of the signed-in user's planned trainings.
#[utoipa::path(
    delete,
    path = "/planned-trainings/{id}/invitations/{user_id}",
    tag = "training-invitations",
    params(
        ("id" = Uuid, Path, description = "Planned training id", example = "6a0d7c1e-2f4b-4c8a-9b3d-5e7f1a2c4d6e"),
        ("user_id" = Uuid, Path, description = "Id of the invited user", example = "3fa85f64-5717-4562-b3fc-2c963f66afa6"),
    ),
    responses(
        (status = 204, description = "Invitation withdrawn"),
        (status = 404, description = "Planned training or invitation not found", body = ErrorResponse),
    )
)]
pub async fn withdraw_invitation(
    State(pool): State<PgPool>,
    user: AuthUser,
    PathParams((id, invitee_id)): PathParams<(Uuid, Uuid)>,
) -> Result<StatusCode, ApiError> {
    ensure_owner(&pool, user.user_id, id).await?;
    if !repository::withdraw(&pool, id, invitee_id).await? {
        return Err(ApiError::NotFound);
    }
    Ok(StatusCode::NO_CONTENT)
}

/// List invited friends
///
/// Returns one page of the friends invited to one of the signed-in user's planned trainings,
/// with their answers, ordered by username.
#[utoipa::path(
    get,
    path = "/planned-trainings/{id}/invitations",
    tag = "training-invitations",
    params(
        ("id" = Uuid, Path, description = "Planned training id", example = "6a0d7c1e-2f4b-4c8a-9b3d-5e7f1a2c4d6e"),
        PageParams,
    ),
    responses(
        (status = 200, description = "One page of invitees", body = Page<Invitee>),
        (status = 404, description = "Planned training not found", body = ErrorResponse),
        (status = 422, description = "Invalid pagination parameters", body = ErrorResponse),
    )
)]
pub async fn list_invitees(
    State(pool): State<PgPool>,
    user: AuthUser,
    PathParams(id): PathParams<Uuid>,
    QueryParams(params): QueryParams<PageParams>,
) -> Result<Json<Page<Invitee>>, ApiError> {
    let page = params.validate()?;
    ensure_owner(&pool, user.user_id, id).await?;
    let items = repository::list_invitees(&pool, id, &page).await?;
    let total = repository::count_invitees(&pool, id).await?;
    Ok(Json(Page::from_fetched(items, page.limit, total, InviteeSortKey::of)))
}

/// List received invitations
///
/// Returns one page of the planned trainings friends have invited the signed-in user to, with
/// their templates, answered or not.
#[utoipa::path(
    get,
    path = "/training-invitations",
    tag = "training-invitations",
    params(PageParams),
    responses(
        (status = 200, description = "One page of invitations", body = Page<ReceivedInvitation>),
        (status = 422, description = "Invalid pagination parameters", body = ErrorResponse),
    )
)]
pub async fn list_received_invitations(
    State(pool): State<PgPool>,
    user: AuthUser,
    QueryParams(params): QueryParams<PageParams>,
) -> Result<Json<Page<ReceivedInvitation>>, ApiError> {
    let page = params.validate()?;
    let items = repository::list_received(&pool, user.user_id, &page).await?;
    let total = repository::count_received(&pool, user.user_id).await?;
    Ok(Json(Page::from_fetched(items, page.limit, total, ReceivedInvitationSortKey::of)))
}

/// Answer invitation
///
/// Accepts or declines an invitation. The answer can be changed at any time.
#[utoipa::path(
    put,
    path = "/training-invitations/{planned_training_id}/response",
    tag = "training-invitations",
    params(("planned_training_id" = Uuid, Path, description = "Planned training id", example = "6a0d7c1e-2f4b-4c8a-9b3d-5e7f1a2c4d6e")),
    request_body = InvitationResponse,
    responses(
        (status = 200, description = "The answered invitation", body = ReceivedInvitation),
        (status = 404, description = "Invitation not found", body = ErrorResponse),
        (status = 422, description = "The answer is neither `accepted` nor `declined`", body = ErrorResponse),
    )
)]
pub async fn respond_to_invitation(
    State(pool): State<PgPool>,
    user: AuthUser,
    PathParams(planned_training_id): PathParams<Uuid>,
    JsonBody(response): JsonBody<InvitationResponse>,
) -> Result<Json<ReceivedInvitation>, ApiError> {
    if response.status == InvitationStatus::Pending {
        return Err(ApiError::Invalid("status must be accepted or declined".to_owned()));
    }
    if !repository::respond(&pool, user.user_id, planned_training_id, response.status).await? {
        return Err(ApiError::NotFound);
    }
    let invitation = repository::get_received(&pool, user.user_id, planned_training_id)
        .await?
        .ok_or(ApiError::Internal)?;
    Ok(Json(invitation))
}

/// Answers `404` for planned trainings of others, like for missing ones.
async fn ensure_owner(pool: &PgPool, user_id: Uuid, planned_training_id: Uuid) -> Result<(), ApiError> {
    if repository::is_owner(pool, user_id, planned_training_id).await? {
        Ok(())
    } else {
        Err(ApiError::NotFound)
    }
}
