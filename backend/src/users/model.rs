use serde::{Deserialize, Serialize};
use utoipa::ToSchema;
use uuid::Uuid;

/// The signed-in user.
#[derive(Serialize, ToSchema)]
pub struct CurrentUser {
    /// The user's id in this API, e.g. the `creator_id` of the exercises they created.
    pub id: Uuid,
    /// The name other users find this user by. Missing until the user has picked one.
    #[schema(example = "daniel_s")]
    pub username: Option<String>,
}

/// Request body for picking the username.
#[derive(Deserialize, ToSchema)]
#[schema(example = json!({ "username": "daniel_s" }))]
pub struct NewUsername {
    /// 3 to 20 characters: lowercase letters, digits and underscores.
    #[schema(example = "daniel_s", min_length = 3, max_length = 20, pattern = "^[a-z0-9_]{3,20}$")]
    pub username: String,
}

/// Another user, as other users see them.
#[derive(Serialize, ToSchema, sqlx::FromRow)]
pub struct UserSummary {
    pub id: Uuid,
    #[schema(example = "daniel_s")]
    pub username: String,
}

/// Sort key of the user search: by username, which is unique.
#[derive(Serialize, Deserialize)]
pub struct UserSortKey {
    pub username: String,
}

impl UserSortKey {
    pub fn of(user: &UserSummary) -> Self {
        Self { username: user.username.clone() }
    }
}
