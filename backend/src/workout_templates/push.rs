use super::repository;
use super::validation::validate;
use crate::error::ApiError;
use crate::sync::entity_type::EntityType;
use crate::sync::push::{PushChange, PushOperation, PushOutcome, PushResult};
use crate::sync::transaction::{RecordStatus, UserTransaction};

/// Applies a pushed change of a workout template. `ApiError::Invalid` rejects only this change.
pub async fn apply(tx: &mut UserTransaction, change: &PushChange) -> Result<PushResult, ApiError> {
    match change.operation {
        PushOperation::Upsert => upsert(tx, change).await,
        PushOperation::Delete => delete(tx, change).await,
    }
}

async fn upsert(tx: &mut UserTransaction, change: &PushChange) -> Result<PushResult, ApiError> {
    let fields = change
        .workout_template
        .as_ref()
        .ok_or_else(|| ApiError::Invalid("workout_template is missing".to_owned()))?;
    validate(fields)?;
    match tx.status(EntityType::WorkoutTemplate, change.id).await? {
        RecordStatus::Unknown | RecordStatus::Live => {
            let template = repository::save(tx, change.id, fields).await?;
            Ok(PushResult { workout_template: Some(template), ..PushResult::new(change, PushOutcome::Applied) })
        }
        RecordStatus::Deleted => Ok(PushResult::new(change, PushOutcome::Deleted)),
        RecordStatus::OtherUser => Err(ApiError::Invalid("id is already in use".to_owned())),
    }
}

/// Deleting something that is already deleted, never existed, or isn't the user's answers
/// `deleted`, so the client drops it.
async fn delete(tx: &mut UserTransaction, change: &PushChange) -> Result<PushResult, ApiError> {
    if tx.status(EntityType::WorkoutTemplate, change.id).await? != RecordStatus::Live {
        return Ok(PushResult::new(change, PushOutcome::Deleted));
    }
    repository::remove(tx, change.id).await?;
    Ok(PushResult::new(change, PushOutcome::Applied))
}
