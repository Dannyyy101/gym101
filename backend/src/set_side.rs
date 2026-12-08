use serde::{Deserialize, Serialize};
use utoipa::ToSchema;

/// The side of the body a set of a per-side exercise is done with, e.g. the arm of a dumbbell
/// curl (decision 0035).
#[derive(Clone, Copy, Debug, PartialEq, Eq, Serialize, Deserialize, ToSchema, sqlx::Type)]
#[serde(rename_all = "snake_case")]
#[sqlx(type_name = "TEXT", rename_all = "snake_case")]
pub enum SetSide {
    Left,
    Right,
}
