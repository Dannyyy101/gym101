//! The record types that take part in the sync. A new type is added to `EntityType` and here;
//! the rest of the sync stays as it is (decision 0021).

use sqlx::PgPool;

use super::entity_type::EntityType;
use super::feed::{FeedItem, live_ids};
use super::push::{PushChange, PushResult};
use super::transaction::UserTransaction;
use crate::error::ApiError;
use crate::exercises;
use crate::food_entries;
use crate::planned_trainings;
use crate::workout_templates;
use crate::workouts;

/// Fills in the records of the feed items that are not deleted, one query per type.
pub async fn attach_records(pool: &PgPool, mut items: Vec<FeedItem>) -> Result<Vec<FeedItem>, sqlx::Error> {
    let mut conn = pool.acquire().await?;
    let mut exercises = exercises::repository::get_many(&mut conn, &live_ids(&items, EntityType::Exercise)).await?;
    let mut templates =
        workout_templates::repository::get_many(&mut conn, &live_ids(&items, EntityType::WorkoutTemplate)).await?;
    let mut workouts = workouts::repository::get_many(&mut conn, &live_ids(&items, EntityType::Workout)).await?;
    let mut food_entries = food_entries::repository::get_many(&mut conn, &live_ids(&items, EntityType::FoodEntry)).await?;
    let mut planned_trainings =
        planned_trainings::repository::get_many(&mut conn, &live_ids(&items, EntityType::PlannedTraining)).await?;
    for item in &mut items {
        match item.entity_type {
            EntityType::Exercise => item.exercise = exercises.remove(&item.id),
            EntityType::WorkoutTemplate => item.workout_template = templates.remove(&item.id),
            EntityType::Workout => item.workout = workouts.remove(&item.id),
            EntityType::FoodEntry => item.food_entry = food_entries.remove(&item.id),
            EntityType::PlannedTraining => item.planned_training = planned_trainings.remove(&item.id),
        }
    }
    Ok(items)
}

/// Applies one pushed change with the handler of its type.
pub async fn apply_push(tx: &mut UserTransaction, entity_type: EntityType, change: &PushChange) -> Result<PushResult, ApiError> {
    match entity_type {
        EntityType::Exercise => exercises::push::apply(tx, change).await,
        EntityType::WorkoutTemplate => workout_templates::push::apply(tx, change).await,
        EntityType::Workout => workouts::push::apply(tx, change).await,
        EntityType::FoodEntry => food_entries::push::apply(tx, change).await,
        EntityType::PlannedTraining => planned_trainings::push::apply(tx, change).await,
    }
}
