use axum::Json;

use super::model::CurrentUser;
use crate::auth::extractor::AuthUser;

/// Get the signed-in user
///
/// Returns the signed-in user, so a client can tell which records it created.
#[utoipa::path(
    get,
    path = "/me",
    tag = "users",
    responses(
        (status = 200, description = "The signed-in user", body = CurrentUser),
    )
)]
pub async fn get_me(user: AuthUser) -> Json<CurrentUser> {
    Json(CurrentUser { id: user.user_id })
}
