use super::model::{WorkoutExercise, WorkoutFields, WorkoutSet};
use crate::error::ApiError;

/// Checks the editable fields of a workout. The referenced exercises and template are not
/// checked: they may be deleted at any time (decisions 0026 and 0031).
pub fn validate(fields: &WorkoutFields) -> Result<(), ApiError> {
    validate_name(&fields.name)?;
    validate_times(fields)?;
    fields.exercises.iter().try_for_each(validate_exercise)
}

fn validate_name(name: &str) -> Result<(), ApiError> {
    if name.trim().is_empty() {
        return Err(ApiError::Invalid("name must not be empty".to_owned()));
    }
    Ok(())
}

fn validate_times(fields: &WorkoutFields) -> Result<(), ApiError> {
    if fields.ended_at < fields.started_at {
        return Err(ApiError::Invalid("ended_at must not be before started_at".to_owned()));
    }
    Ok(())
}

fn validate_exercise(exercise: &WorkoutExercise) -> Result<(), ApiError> {
    if exercise.sets.is_empty() {
        return Err(ApiError::Invalid("every exercise needs at least one set".to_owned()));
    }
    exercise.sets.iter().try_for_each(validate_set)
}

fn validate_set(set: &WorkoutSet) -> Result<(), ApiError> {
    let counts = [set.reps, set.duration_seconds];
    let amounts = [set.weight_kg, set.distance_meters];
    let all_valid = counts.into_iter().flatten().all(|count| count >= 0)
        && amounts.into_iter().flatten().all(|amount| amount.is_finite() && amount >= 0.0);
    if !all_valid {
        return Err(ApiError::Invalid("set values must not be negative".to_owned()));
    }
    Ok(())
}
