use chrono::{DateTime, NaiveDate, Utc};
use serde::{Deserialize, Serialize};
use utoipa::ToSchema;
use uuid::Uuid;

use super::recurrence::Recurrence;

/// What takes place instead of one occurrence of a series.
#[derive(Clone, Debug, Serialize, Deserialize, ToSchema)]
pub struct OccurrenceReplacement {
    pub date: NaiveDate,
    pub template_id: Uuid,
}

/// One occurrence of a series that differs from the rule.
#[derive(Clone, Debug, Serialize, Deserialize, ToSchema)]
pub struct OccurrenceException {
    /// The day the rule puts this occurrence on.
    pub date: NaiveDate,
    /// Missing if the occurrence was removed.
    #[schema(nullable = false)]
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub replacement: Option<OccurrenceReplacement>,
}

/// The editable fields of a planned training. Days are calendar days without time zone.
#[derive(Clone, Debug, Serialize, Deserialize, ToSchema)]
pub struct PlannedTrainingFields {
    /// The workout template to train. It may have been deleted since.
    pub template_id: Uuid,
    /// The day of the training; for a series, the day it starts.
    pub date: NaiveDate,
    /// Missing for a training that happens once.
    #[schema(nullable = false)]
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub recurrence: Option<Recurrence>,
    /// Changed or removed occurrences of a series.
    #[serde(default)]
    pub exceptions: Vec<OccurrenceException>,
    /// Set on a series that replaces the later part of another one. The invitations of that one
    /// are copied when this one is created.
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub continues_id: Option<Uuid>,
}

/// A planned training as returned by the API.
#[derive(Serialize, ToSchema)]
pub struct PlannedTraining {
    pub id: Uuid,
    pub creator_id: Uuid,
    /// Server-assigned change version, increases with every change.
    pub version: i64,
    pub created_at: DateTime<Utc>,
    pub updated_at: DateTime<Utc>,
    #[serde(flatten)]
    pub fields: PlannedTrainingFields,
}
