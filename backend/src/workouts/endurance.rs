use serde::{Deserialize, Serialize};
use utoipa::ToSchema;

/// The sport of a run, ride or swim (decision 0082).
#[derive(Clone, Copy, Debug, PartialEq, Eq, Serialize, Deserialize, ToSchema, sqlx::Type)]
#[serde(rename_all = "snake_case")]
#[sqlx(type_name = "TEXT", rename_all = "snake_case")]
pub enum EnduranceSport {
    Running,
    Cycling,
    Swimming,
}

/// Where a run, ride or swim took place, as Apple's Workout app records it.
#[derive(Clone, Copy, Debug, PartialEq, Eq, Serialize, Deserialize, ToSchema, sqlx::Type)]
#[serde(rename_all = "snake_case")]
#[sqlx(type_name = "TEXT", rename_all = "snake_case")]
pub enum EnduranceLocation {
    Indoor,
    Outdoor,
    Pool,
    OpenWater,
}

/// What makes a workout a run, ride or swim. Such a workout has no exercises.
#[derive(Clone, Debug, Serialize, Deserialize, ToSchema)]
#[schema(example = json!({ "sport": "running", "location": "outdoor", "duration_seconds": 2147, "distance_meters": 6100 }))]
pub struct WorkoutEndurance {
    #[schema(schema_with = crate::openapi::open_enum::<EnduranceSport>)]
    pub sport: EnduranceSport,
    /// Missing if the recording app didn't store it.
    #[schema(schema_with = crate::openapi::open_enum::<EnduranceLocation>)]
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub location: Option<EnduranceLocation>,
    /// The time the workout ran, without pauses. At most the time from start to end.
    #[schema(minimum = 0, example = 2147)]
    pub duration_seconds: i32,
    /// Missing if the workout measured no distance, e.g. an indoor ride without a sensor.
    #[schema(minimum = 0, example = 6100)]
    pub distance_meters: Option<f64>,
}
