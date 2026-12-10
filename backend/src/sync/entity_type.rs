use serde::de::IntoDeserializer;
use serde::de::value::{Error, StrDeserializer};
use serde::{Deserialize, Serialize};
use utoipa::ToSchema;

use super::scope::ScopeKind;

/// Type of a synced record. New types are added over time; clients skip types they don't know.
#[derive(Clone, Copy, Debug, PartialEq, Eq, Hash, Serialize, Deserialize, ToSchema, sqlx::Type)]
#[serde(rename_all = "snake_case")]
#[sqlx(type_name = "TEXT", rename_all = "snake_case")]
pub enum EntityType {
    Exercise,
    WorkoutTemplate,
    Workout,
    FoodEntry,
    PlannedTraining,
}

impl EntityType {
    /// The type with this name, `None` if the server doesn't know it.
    pub fn parse(name: &str) -> Option<Self> {
        let deserializer: StrDeserializer<'_, Error> = name.into_deserializer();
        Self::deserialize(deserializer).ok()
    }

    /// The scope records of this type belong to.
    pub fn scope(self) -> ScopeKind {
        match self {
            EntityType::Exercise => ScopeKind::Shared,
            EntityType::WorkoutTemplate => ScopeKind::User,
            EntityType::Workout => ScopeKind::User,
            EntityType::FoodEntry => ScopeKind::User,
            EntityType::PlannedTraining => ScopeKind::User,
        }
    }
}
