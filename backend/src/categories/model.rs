use chrono::{DateTime, Utc};
use serde::Serialize;
use sqlx::FromRow;
use utoipa::ToSchema;
use uuid::Uuid;

/// Kind of training an exercise belongs to, e.g. strength training.
#[derive(Serialize, ToSchema, FromRow)]
pub struct Category {
    pub id: Uuid,
    /// Server-assigned change version, increases with every change.
    pub version: i64,
    pub created_at: DateTime<Utc>,
    pub updated_at: DateTime<Utc>,
    pub name: String,
}
