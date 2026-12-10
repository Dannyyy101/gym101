use serde::{Deserialize, Serialize};
use utoipa::ToSchema;
use uuid::Uuid;

use crate::planned_trainings::model::PlannedTraining;
use crate::users::model::UserSummary;
use crate::workout_templates::model::WorkoutTemplate;

/// How an invited user answered.
#[derive(Clone, Copy, Debug, PartialEq, Eq, Serialize, Deserialize, ToSchema, sqlx::Type)]
#[serde(rename_all = "snake_case")]
#[sqlx(type_name = "TEXT", rename_all = "snake_case")]
pub enum InvitationStatus {
    Pending,
    Accepted,
    Declined,
}

/// A friend invited to one of the signed-in user's planned trainings.
#[derive(Serialize, ToSchema, sqlx::FromRow)]
pub struct Invitee {
    #[sqlx(flatten)]
    pub user: UserSummary,
    #[schema(schema_with = crate::openapi::open_enum::<InvitationStatus>)]
    pub status: InvitationStatus,
}

/// A planned training of a friend that the signed-in user is invited to.
#[derive(Serialize, ToSchema)]
pub struct ReceivedInvitation {
    /// Who invited.
    pub host: UserSummary,
    #[schema(schema_with = crate::openapi::open_enum::<InvitationStatus>)]
    pub status: InvitationStatus,
    pub planned_training: PlannedTraining,
    /// The template of the planned training.
    pub template: WorkoutTemplate,
    /// The templates of occurrences that train something else than `template`.
    pub replacement_templates: Vec<WorkoutTemplate>,
}

/// Request body for answering an invitation.
#[derive(Deserialize, ToSchema)]
#[schema(example = json!({ "status": "accepted" }))]
pub struct InvitationResponse {
    /// `accepted` or `declined`.
    #[schema(example = "accepted")]
    pub status: InvitationStatus,
}

/// Sort key of the invitee list: by username, which is unique.
#[derive(Serialize, Deserialize)]
pub struct InviteeSortKey {
    pub username: String,
}

impl InviteeSortKey {
    pub fn of(invitee: &Invitee) -> Self {
        Self { username: invitee.user.username.clone() }
    }
}

/// Sort key of the received invitations: by the id of the planned training.
#[derive(Serialize, Deserialize)]
pub struct ReceivedInvitationSortKey {
    pub planned_training_id: Uuid,
}

impl ReceivedInvitationSortKey {
    pub fn of(invitation: &ReceivedInvitation) -> Self {
        Self { planned_training_id: invitation.planned_training.id }
    }
}
