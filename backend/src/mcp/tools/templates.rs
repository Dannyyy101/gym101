//! Tool that creates workout templates (#44).

use rmcp::handler::server::wrapper::Parameters;
use rmcp::model::CallToolResult;
use rmcp::{ErrorData, tool, tool_router};
use schemars::JsonSchema;
use serde::Deserialize;
use sqlx::PgPool;
use uuid::Uuid;

use crate::error::ApiError;
use crate::mcp::server::Gym101Mcp;
use crate::mcp::tool_result::tool_result;
use crate::mcp::user::McpUser;
use crate::set_side::SetSide;
use crate::sync::entity_type::EntityType;
use crate::sync::transaction::{RecordStatus, UserTransaction};
use crate::workout_templates::model::{TemplateExercise, TemplateSet, WorkoutTemplate, WorkoutTemplateFields};
use crate::workout_templates::repository;
use crate::workout_templates::validation::validate;

/// The side a set of a per-side exercise is done with.
#[derive(Clone, Copy, Deserialize, JsonSchema)]
#[serde(rename_all = "snake_case")]
pub enum SideArg {
    Left,
    Right,
}

/// The target values of one set. Fill in the values of the exercise's tracking type:
/// `weight_reps` → reps and weight_kg, `reps` → reps, `time` → duration_seconds,
/// `distance` → distance_meters.
#[derive(Deserialize, JsonSchema)]
pub struct TemplateSetArgs {
    /// Only for exercises tracked per side (`unilateral`): one set per side, `left` or `right`.
    pub side: Option<SideArg>,
    /// Target repetitions.
    pub reps: Option<i32>,
    /// Target weight in kilograms.
    pub weight_kg: Option<f64>,
    /// Target duration in seconds.
    pub duration_seconds: Option<i32>,
    /// Target distance in meters.
    pub distance_meters: Option<f64>,
    /// Rest after this set in seconds. Omit it for no rest timer.
    pub rest_seconds: Option<i32>,
}

/// An exercise of the template with its sets, in order.
#[derive(Deserialize, JsonSchema)]
pub struct TemplateExerciseArgs {
    /// Id of the exercise, from list_exercises.
    pub exercise_id: Uuid,
    /// At least one set.
    pub sets: Vec<TemplateSetArgs>,
}

#[derive(Deserialize, JsonSchema)]
pub struct NewTemplateArgs {
    /// Name of the template, e.g. "Push Day".
    pub name: String,
    /// The exercises in the order they are trained. The same exercise may appear more than once.
    pub exercises: Vec<TemplateExerciseArgs>,
}

#[tool_router(router = template_tools, vis = "pub(crate)")]
impl Gym101Mcp {
    /// Creates a workout template for the user with exercises and target sets. It appears in the
    /// app after the next sync. Returns the created template.
    #[tool]
    async fn create_workout_template(
        &self,
        user: McpUser,
        Parameters(args): Parameters<NewTemplateArgs>,
    ) -> Result<CallToolResult, ErrorData> {
        tool_result(create_template(&self.pool, user.user_id, args.into()).await)
    }
}

/// Stores a new template with an id generated here, like the create endpoint does with the
/// client's id.
async fn create_template(pool: &PgPool, user_id: Uuid, fields: WorkoutTemplateFields) -> Result<WorkoutTemplate, ApiError> {
    validate(&fields)?;
    let id = Uuid::new_v4();
    let mut tx = UserTransaction::begin(pool, user_id, &[EntityType::WorkoutTemplate.scope()]).await?;
    if tx.status(EntityType::WorkoutTemplate, id).await? != RecordStatus::Unknown {
        return Err(ApiError::AlreadyExists);
    }
    let template = repository::save(&mut tx, id, &fields).await?;
    tx.commit().await?;
    Ok(template)
}

impl From<NewTemplateArgs> for WorkoutTemplateFields {
    fn from(args: NewTemplateArgs) -> Self {
        WorkoutTemplateFields {
            name: args.name,
            exercises: args.exercises.into_iter().map(Into::into).collect(),
            origin_id: None,
        }
    }
}

impl From<TemplateExerciseArgs> for TemplateExercise {
    fn from(args: TemplateExerciseArgs) -> Self {
        TemplateExercise { exercise_id: args.exercise_id, sets: args.sets.into_iter().map(Into::into).collect() }
    }
}

impl From<TemplateSetArgs> for TemplateSet {
    fn from(args: TemplateSetArgs) -> Self {
        TemplateSet {
            side: args.side.map(Into::into),
            reps: args.reps,
            weight_kg: args.weight_kg,
            duration_seconds: args.duration_seconds,
            distance_meters: args.distance_meters,
            rest_seconds: args.rest_seconds,
        }
    }
}

impl From<SideArg> for SetSide {
    fn from(side: SideArg) -> Self {
        match side {
            SideArg::Left => SetSide::Left,
            SideArg::Right => SetSide::Right,
        }
    }
}
