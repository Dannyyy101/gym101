use std::collections::HashSet;

use sqlx::PgConnection;
use uuid::Uuid;

use super::model::{BodyPartLoad, ExerciseFields};
use crate::categories;
use crate::error::ApiError;

const MIN_INTENSITY: i16 = 1;
const MAX_INTENSITY: i16 = 5;

/// Checks the editable fields of an exercise.
pub fn validate(fields: &ExerciseFields) -> Result<(), ApiError> {
    validate_name(&fields.name)?;
    validate_intensities(&fields.body_parts)?;
    validate_unique_body_parts(&fields.body_parts)
}

/// Checks that the exercise's category exists.
pub async fn validate_category(conn: &mut PgConnection, category_id: Uuid) -> Result<(), ApiError> {
    if !categories::repository::exists(conn, category_id).await? {
        return Err(ApiError::Invalid("category does not exist".to_owned()));
    }
    Ok(())
}

fn validate_name(name: &str) -> Result<(), ApiError> {
    if name.trim().is_empty() {
        return Err(ApiError::Invalid("name must not be empty".to_owned()));
    }
    Ok(())
}

fn validate_intensities(body_parts: &[BodyPartLoad]) -> Result<(), ApiError> {
    let all_in_range = body_parts
        .iter()
        .all(|load| (MIN_INTENSITY..=MAX_INTENSITY).contains(&load.intensity));
    if !all_in_range {
        return Err(ApiError::Invalid("intensity must be between 1 and 5".to_owned()));
    }
    Ok(())
}

fn validate_unique_body_parts(body_parts: &[BodyPartLoad]) -> Result<(), ApiError> {
    let mut seen = HashSet::new();
    let all_unique = body_parts.iter().all(|load| seen.insert(load.body_part));
    if !all_unique {
        return Err(ApiError::Invalid("each body part may appear only once".to_owned()));
    }
    Ok(())
}
