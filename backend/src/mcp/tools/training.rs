//! Tools that read the training data (#43): workouts, workout templates, and exercises.

use rmcp::handler::server::wrapper::Parameters;
use rmcp::model::CallToolResult;
use rmcp::{ErrorData, tool, tool_router};
use schemars::JsonSchema;
use serde::Deserialize;
use sqlx::PgPool;
use uuid::Uuid;

use super::page::PageArgs;
use crate::error::ApiError;
use crate::exercises;
use crate::exercises::model::{Exercise, ExerciseSortKey};
use crate::mcp::server::Gym101Mcp;
use crate::mcp::tool_result::tool_result;
use crate::mcp::user::McpUser;
use crate::pagination::{Page, PageParams};
use crate::workout_templates;
use crate::workout_templates::model::{WorkoutTemplate, WorkoutTemplateSortKey};
use crate::workouts;
use crate::workouts::model::{Workout, WorkoutSortKey};

#[derive(Deserialize, JsonSchema)]
pub struct WorkoutArgs {
    /// Id of the workout.
    pub workout_id: Uuid,
}

#[derive(Deserialize, JsonSchema)]
pub struct TemplateArgs {
    /// Id of the workout template.
    pub template_id: Uuid,
}

#[derive(Deserialize, JsonSchema)]
pub struct ExerciseArgs {
    /// Id of the exercise.
    pub exercise_id: Uuid,
}

#[tool_router(router = training_tools, vis = "pub(crate)")]
impl Gym101Mcp {
    /// Lists the user's finished workouts, newest first, with their exercises and sets. Sets hold
    /// reps, weight in kg, duration in seconds, or distance in meters, depending on the exercise.
    /// Exercises are referenced by id (see get_exercise). Paginated: pass `next_cursor` as `cursor`.
    #[tool(annotations(read_only_hint = true))]
    async fn list_workouts(&self, user: McpUser, Parameters(args): Parameters<PageArgs>) -> Result<CallToolResult, ErrorData> {
        tool_result(workout_page(&self.pool, user.user_id, args.into()).await)
    }

    /// Returns one of the user's workouts with its exercises and sets.
    #[tool(annotations(read_only_hint = true))]
    async fn get_workout(&self, user: McpUser, Parameters(args): Parameters<WorkoutArgs>) -> Result<CallToolResult, ErrorData> {
        tool_result(workout(&self.pool, user.user_id, args.workout_id).await)
    }

    /// Lists the user's workout templates by name, with their exercises and target sets
    /// (including rest in seconds). Paginated: pass `next_cursor` as `cursor`.
    #[tool(annotations(read_only_hint = true))]
    async fn list_workout_templates(
        &self,
        user: McpUser,
        Parameters(args): Parameters<PageArgs>,
    ) -> Result<CallToolResult, ErrorData> {
        tool_result(template_page(&self.pool, user.user_id, args.into()).await)
    }

    /// Returns one of the user's workout templates with its exercises and target sets.
    #[tool(annotations(read_only_hint = true))]
    async fn get_workout_template(
        &self,
        user: McpUser,
        Parameters(args): Parameters<TemplateArgs>,
    ) -> Result<CallToolResult, ErrorData> {
        tool_result(template(&self.pool, user.user_id, args.template_id).await)
    }

    /// Lists the exercises all users share, by name, with tracking type (what a set records),
    /// equipment, whether they are tracked per side, and the body parts they work. Paginated: pass
    /// `next_cursor` as `cursor`.
    #[tool(annotations(read_only_hint = true))]
    async fn list_exercises(&self, Parameters(args): Parameters<PageArgs>) -> Result<CallToolResult, ErrorData> {
        tool_result(exercise_page(&self.pool, args.into()).await)
    }

    /// Returns one exercise.
    #[tool(annotations(read_only_hint = true))]
    async fn get_exercise(&self, Parameters(args): Parameters<ExerciseArgs>) -> Result<CallToolResult, ErrorData> {
        tool_result(exercise(&self.pool, args.exercise_id).await)
    }
}

async fn workout_page(pool: &PgPool, user_id: Uuid, params: PageParams) -> Result<Page<Workout>, ApiError> {
    let page = params.validate()?;
    let items = workouts::repository::list(pool, user_id, &page).await?;
    let total = workouts::repository::count(pool, user_id).await?;
    Ok(Page::from_fetched(items, page.limit, total, WorkoutSortKey::of))
}

async fn workout(pool: &PgPool, user_id: Uuid, id: Uuid) -> Result<Workout, ApiError> {
    let mut conn = pool.acquire().await?;
    workouts::repository::get(&mut conn, user_id, id).await?.ok_or(ApiError::NotFound)
}

async fn template_page(pool: &PgPool, user_id: Uuid, params: PageParams) -> Result<Page<WorkoutTemplate>, ApiError> {
    let page = params.validate()?;
    let items = workout_templates::repository::list(pool, user_id, &page).await?;
    let total = workout_templates::repository::count(pool, user_id).await?;
    Ok(Page::from_fetched(items, page.limit, total, WorkoutTemplateSortKey::of))
}

async fn template(pool: &PgPool, user_id: Uuid, id: Uuid) -> Result<WorkoutTemplate, ApiError> {
    let mut conn = pool.acquire().await?;
    workout_templates::repository::get(&mut conn, user_id, id).await?.ok_or(ApiError::NotFound)
}

async fn exercise_page(pool: &PgPool, params: PageParams) -> Result<Page<Exercise>, ApiError> {
    let page = params.validate()?;
    let items = exercises::repository::list(pool, &page).await?;
    let total = exercises::repository::count(pool).await?;
    Ok(Page::from_fetched(items, page.limit, total, ExerciseSortKey::of))
}

async fn exercise(pool: &PgPool, id: Uuid) -> Result<Exercise, ApiError> {
    let mut conn = pool.acquire().await?;
    exercises::repository::get(&mut conn, id).await?.ok_or(ApiError::NotFound)
}
