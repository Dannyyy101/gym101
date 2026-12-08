use super::permissions::{ONLY_CREATOR_DELETES, is_creator};
use super::repository;
use super::validation::{validate, validate_category};
use crate::error::ApiError;
use crate::sync::entity_type::EntityType;
use crate::sync::push::{PushChange, PushOperation, PushOutcome, PushResult};
use crate::sync::transaction::{RecordStatus, UserTransaction};

/// Applies a pushed change of an exercise. `ApiError::Invalid` rejects only this change.
pub async fn apply(tx: &mut UserTransaction, change: &PushChange) -> Result<PushResult, ApiError> {
    match change.operation {
        PushOperation::Upsert => upsert(tx, change).await,
        PushOperation::Delete => delete(tx, change).await,
    }
}

async fn upsert(tx: &mut UserTransaction, change: &PushChange) -> Result<PushResult, ApiError> {
    let fields = change
        .exercise
        .as_ref()
        .ok_or_else(|| ApiError::Invalid("exercise is missing".to_owned()))?;
    validate(fields)?;
    validate_category(tx.conn(), fields.category_id).await?;
    match tx.status(EntityType::Exercise, change.id).await? {
        RecordStatus::Unknown | RecordStatus::Live => {
            let exercise = repository::save(tx, change.id, fields).await?;
            Ok(PushResult { exercise: Some(exercise), ..PushResult::new(change, PushOutcome::Applied) })
        }
        RecordStatus::Deleted => Ok(PushResult::new(change, PushOutcome::Deleted)),
        RecordStatus::OtherUser => Err(ApiError::Invalid("id is already in use".to_owned())),
    }
}

/// Deleting something that is already deleted or never existed answers `deleted`, so the client
/// drops it. Only the creator may delete an exercise (decision 0024); others get `forbidden`
/// with the exercise, so the client brings it back.
async fn delete(tx: &mut UserTransaction, change: &PushChange) -> Result<PushResult, ApiError> {
    if tx.status(EntityType::Exercise, change.id).await? != RecordStatus::Live {
        return Ok(PushResult::new(change, PushOutcome::Deleted));
    }
    if !is_creator(tx, change.id).await? {
        let exercise = repository::get(tx.conn(), change.id).await?;
        return Ok(PushResult { exercise, ..PushResult::forbidden(change, ONLY_CREATOR_DELETES.to_owned()) });
    }
    repository::remove(tx, change.id).await?;
    Ok(PushResult::new(change, PushOutcome::Applied))
}
