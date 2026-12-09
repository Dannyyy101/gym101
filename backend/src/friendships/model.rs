use chrono::{DateTime, Utc};
use serde::{Deserialize, Serialize};
use sqlx::FromRow;
use utoipa::ToSchema;
use uuid::Uuid;

use crate::users::model::UserSummary;

/// Request body for sending a friend request.
#[derive(Deserialize, ToSchema)]
#[schema(example = json!({ "user_id": "3fa85f64-5717-4562-b3fc-2c963f66afa6" }))]
pub struct NewFriendRequest {
    /// The user to send the request to, e.g. an `id` from the user search.
    #[schema(example = "3fa85f64-5717-4562-b3fc-2c963f66afa6")]
    pub user_id: Uuid,
}

/// A friend request that has not been answered yet. `user` is the other user: the sender of an
/// incoming and the receiver of an outgoing request.
#[derive(Serialize, ToSchema)]
pub struct FriendRequest {
    pub id: Uuid,
    pub user: UserSummary,
    pub created_at: DateTime<Utc>,
}

/// A friend.
#[derive(Serialize, ToSchema, FromRow)]
pub struct Friend {
    #[sqlx(flatten)]
    pub user: UserSummary,
    /// When the friendship started.
    pub since: DateTime<Utc>,
}

/// Sort key of the request lists: newest first, then by id.
#[derive(Serialize, Deserialize)]
pub struct FriendRequestSortKey {
    pub created_at: DateTime<Utc>,
    pub id: Uuid,
}

impl FriendRequestSortKey {
    pub fn of(request: &FriendRequest) -> Self {
        Self { created_at: request.created_at, id: request.id }
    }
}

/// Sort key of the friends list: by username, which is unique.
#[derive(Serialize, Deserialize)]
pub struct FriendSortKey {
    pub username: String,
}

impl FriendSortKey {
    pub fn of(friend: &Friend) -> Self {
        Self { username: friend.user.username.clone() }
    }
}
