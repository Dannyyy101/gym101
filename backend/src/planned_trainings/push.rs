use super::model::{PlannedTraining, PlannedTrainingFields};
use super::repository;
use super::validation::validate;
use crate::error::ApiError;
use crate::sync::entity_type::EntityType;
use crate::sync::push::{PushChange, PushOperation, PushOutcome, PushResult};
use crate::sync::transaction::{RecordStatus, UserTransaction};
use crate::training_invitations;

/// Applies a pushed change of a planned training. `ApiError::Invalid` rejects only this change.
pub async fn apply(tx: &mut UserTransaction, change: &PushChange) -> Result<PushResult, ApiError> {
    match change.operation {
        PushOperation::Upsert => upsert(tx, change).await,
        PushOperation::Delete => delete(tx, change).await,
    }
}

async fn upsert(tx: &mut UserTransaction, change: &PushChange) -> Result<PushResult, ApiError> {
    let fields = change
        .planned_training
        .as_ref()
        .ok_or_else(|| ApiError::Invalid("planned_training is missing".to_owned()))?;
    validate(fields)?;
    match tx.status(EntityType::PlannedTraining, change.id).await? {
        RecordStatus::Unknown => Ok(applied(change, create(tx, change, fields).await?)),
        RecordStatus::Live => Ok(applied(change, repository::save(tx, change.id, fields).await?)),
        RecordStatus::Deleted => Ok(PushResult::new(change, PushOutcome::Deleted)),
        RecordStatus::OtherUser => Err(ApiError::Invalid("id is already in use".to_owned())),
    }
}

/// Stores a new planned training. A series that continues another one takes over its invitations.
async fn create(
    tx: &mut UserTransaction,
    change: &PushChange,
    fields: &PlannedTrainingFields,
) -> Result<PlannedTraining, ApiError> {
    let planned_training = repository::save(tx, change.id, fields).await?;
    if let Some(continued_id) = fields.continues_id {
        let owner_id = tx.user_id();
        training_invitations::repository::copy(tx.conn(), owner_id, continued_id, change.id).await?;
    }
    Ok(planned_training)
}

fn applied(change: &PushChange, planned_training: PlannedTraining) -> PushResult {
    PushResult { planned_training: Some(planned_training), ..PushResult::new(change, PushOutcome::Applied) }
}

/// Deleting something that is already deleted, never existed, or isn't the user's answers
/// `deleted`, so the client drops it.
async fn delete(tx: &mut UserTransaction, change: &PushChange) -> Result<PushResult, ApiError> {
    if tx.status(EntityType::PlannedTraining, change.id).await? != RecordStatus::Live {
        return Ok(PushResult::new(change, PushOutcome::Deleted));
    }
    repository::remove(tx, change.id).await?;
    Ok(PushResult::new(change, PushOutcome::Applied))
}
