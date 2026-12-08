use uuid::Uuid;

use super::repository;
use crate::sync::transaction::UserTransaction;

/// Error message when someone other than the creator deletes an exercise (decision 0024).
pub const ONLY_CREATOR_DELETES: &str = "only the creator can delete an exercise";

/// Whether the transaction's user created the exercise. Every user may edit an exercise; only
/// its creator may delete it.
pub async fn is_creator(tx: &mut UserTransaction, id: Uuid) -> Result<bool, sqlx::Error> {
    let user_id = tx.user_id();
    Ok(repository::creator_id(tx.conn(), id).await? == Some(user_id))
}
