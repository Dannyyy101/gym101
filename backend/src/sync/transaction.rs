use sqlx::{PgConnection, PgPool, Postgres, Transaction};
use uuid::Uuid;

use super::entity_type::EntityType;
use super::scope::ScopeKind;

/// Seed of the per-scope advisory lock keys.
const SCOPE_LOCK_SEED: i64 = 7_101_001;

/// Where a record stands for the user of a transaction.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum RecordStatus {
    /// The id was never used.
    Unknown,
    /// The record exists and the user can see it.
    Live,
    /// The record was deleted; its tombstone stays.
    Deleted,
    /// The id belongs to a record of another user.
    OtherUser,
}

/// A transaction that writes synced records on behalf of one user.
///
/// It takes the advisory lock of every scope it writes when it starts and keeps them until it
/// ends, so the versions of a scope commit in the order they were taken. Without it, a client
/// could read version 11 before version 10 commits and skip 10 forever. The locks are taken in
/// the order of `ScopeKind`, so two transactions never wait for each other in a circle.
pub struct UserTransaction {
    tx: Transaction<'static, Postgres>,
    user_id: Uuid,
    locked: Vec<ScopeKind>,
}

impl UserTransaction {
    /// Starts a transaction that may write records of the given scope kinds.
    pub async fn begin(pool: &PgPool, user_id: Uuid, scopes: &[ScopeKind]) -> Result<Self, sqlx::Error> {
        let mut locked = scopes.to_vec();
        locked.sort();
        locked.dedup();
        let mut tx = pool.begin().await?;
        for kind in &locked {
            lock_scope(&mut tx, &kind.key(user_id)).await?;
        }
        Ok(Self { tx, user_id, locked })
    }

    pub fn user_id(&self) -> Uuid {
        self.user_id
    }

    pub fn conn(&mut self) -> &mut PgConnection {
        &mut self.tx
    }

    /// Where the record with this id stands for the user.
    pub async fn status(&mut self, entity_type: EntityType, id: Uuid) -> Result<RecordStatus, sqlx::Error> {
        let row: Option<(String, bool)> =
            sqlx::query_as("SELECT scope, deleted FROM sync_changes WHERE entity_type = $1 AND entity_id = $2")
                .bind(entity_type)
                .bind(id)
                .fetch_optional(&mut *self.tx)
                .await?;
        let own_scope = entity_type.scope().key(self.user_id);
        Ok(match row {
            None => RecordStatus::Unknown,
            Some((scope, _)) if scope != own_scope => RecordStatus::OtherUser,
            Some((_, true)) => RecordStatus::Deleted,
            Some((_, false)) => RecordStatus::Live,
        })
    }

    /// Records a change of a record the user can see and returns its new version. `None` if the
    /// id belongs to another user; then nothing is recorded. The transaction must have been
    /// started with the scope of `entity_type`.
    pub async fn record_change(&mut self, entity_type: EntityType, id: Uuid, deleted: bool) -> Result<Option<i64>, sqlx::Error> {
        debug_assert!(self.locked.contains(&entity_type.scope()), "scope of {entity_type:?} is not locked");
        sqlx::query_scalar(
            "INSERT INTO sync_changes (scope, entity_type, entity_id, version, deleted)
             VALUES ($1, $2, $3, nextval('change_version_seq'), $4)
             ON CONFLICT (entity_type, entity_id) DO UPDATE
                 SET version = EXCLUDED.version, deleted = EXCLUDED.deleted
                 WHERE sync_changes.scope = EXCLUDED.scope
             RETURNING version",
        )
        .bind(entity_type.scope().key(self.user_id))
        .bind(entity_type)
        .bind(id)
        .bind(deleted)
        .fetch_optional(&mut *self.tx)
        .await
    }

    /// Starts a part of the transaction that can be undone on its own.
    pub async fn savepoint(&mut self) -> Result<(), sqlx::Error> {
        sqlx::query("SAVEPOINT change").execute(&mut *self.tx).await?;
        Ok(())
    }

    /// Keeps what happened since `savepoint`.
    pub async fn release_savepoint(&mut self) -> Result<(), sqlx::Error> {
        sqlx::query("RELEASE SAVEPOINT change").execute(&mut *self.tx).await?;
        Ok(())
    }

    /// Undoes what happened since `savepoint`.
    pub async fn rollback_to_savepoint(&mut self) -> Result<(), sqlx::Error> {
        sqlx::query("ROLLBACK TO SAVEPOINT change").execute(&mut *self.tx).await?;
        Ok(())
    }

    pub async fn commit(self) -> Result<(), sqlx::Error> {
        self.tx.commit().await
    }
}

async fn lock_scope(tx: &mut Transaction<'static, Postgres>, key: &str) -> Result<(), sqlx::Error> {
    sqlx::query("SELECT pg_advisory_xact_lock(hashtextextended($1, $2))")
        .bind(key)
        .bind(SCOPE_LOCK_SEED)
        .execute(&mut **tx)
        .await?;
    Ok(())
}
