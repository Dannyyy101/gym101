use serde::Serialize;
use utoipa::ToSchema;
use uuid::Uuid;

/// The signed-in user.
#[derive(Serialize, ToSchema)]
pub struct CurrentUser {
    /// The user's id in this API, e.g. the `creator_id` of the exercises they created.
    pub id: Uuid,
}
