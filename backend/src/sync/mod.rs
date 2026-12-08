//! Sync of the records a user can see (decisions 0021, 0024): every write is recorded in
//! `sync_changes` with its scope and a version, clients read the changes after the position they
//! have reached in each scope (`/sync/changes`) and send their own changes in batches
//! (`/sync/push`).

pub mod cursor;
pub mod entity_type;
pub mod feed;
pub mod handlers;
pub mod params;
pub mod push;
pub mod registry;
pub mod scope;
pub mod transaction;
