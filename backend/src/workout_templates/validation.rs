use super::model::{TemplateExercise, TemplateSet, WorkoutTemplateFields};
use crate::error::ApiError;

/// Checks the editable fields of a workout template. The referenced exercises are not checked:
/// they are shared and may be deleted at any time by their creator (decision 0026).
pub fn validate(fields: &WorkoutTemplateFields) -> Result<(), ApiError> {
    validate_name(&fields.name)?;
    fields.exercises.iter().try_for_each(validate_exercise)
}

fn validate_name(name: &str) -> Result<(), ApiError> {
    if name.trim().is_empty() {
        return Err(ApiError::Invalid("name must not be empty".to_owned()));
    }
    Ok(())
}

fn validate_exercise(exercise: &TemplateExercise) -> Result<(), ApiError> {
    if exercise.sets.is_empty() {
        return Err(ApiError::Invalid("every exercise needs at least one set".to_owned()));
    }
    exercise.sets.iter().try_for_each(validate_set)
}

fn validate_set(set: &TemplateSet) -> Result<(), ApiError> {
    let counts = [set.reps, set.duration_seconds, set.rest_seconds];
    let amounts = [set.weight_kg, set.distance_meters];
    let all_valid = counts.into_iter().flatten().all(|count| count >= 0)
        && amounts.into_iter().flatten().all(|amount| amount.is_finite() && amount >= 0.0);
    if !all_valid {
        return Err(ApiError::Invalid("set values must not be negative".to_owned()));
    }
    Ok(())
}
