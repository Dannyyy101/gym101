use chrono::{DateTime, Utc};
use serde::{Deserialize, Serialize};
use utoipa::ToSchema;
use uuid::Uuid;

use crate::users::model::UserSummary;
use crate::workouts::model::Workout;

/// A finished workout in the feed, with its likes and reactions as the signed-in user sees them.
#[derive(Serialize, ToSchema)]
pub struct FeedPost {
    /// The user who did the workout.
    pub author: UserSummary,
    pub workout: Workout,
    /// Number of users who liked the workout.
    pub like_count: i64,
    /// Whether the signed-in user liked the workout.
    pub liked: bool,
    /// The emojis users reacted with, most used first.
    pub reactions: Vec<ReactionCount>,
    /// The emoji the signed-in user reacted with. Missing if they haven't reacted.
    #[serde(skip_serializing_if = "Option::is_none")]
    #[schema(example = "🔥")]
    pub own_reaction: Option<String>,
}

/// How many users reacted to a workout with one emoji.
#[derive(Clone, Serialize, ToSchema)]
pub struct ReactionCount {
    #[schema(example = "🔥")]
    pub emoji: String,
    #[schema(minimum = 1)]
    pub count: i64,
}

/// Request body for reacting to a workout.
#[derive(Deserialize, ToSchema)]
#[schema(example = json!({ "emoji": "🔥" }))]
pub struct NewReaction {
    /// Exactly one emoji. Replaces the signed-in user's previous reaction.
    #[schema(example = "🔥")]
    pub emoji: String,
}

/// Sort key of the feed: newest end first, then by id for workouts that ended at the same time.
#[derive(Serialize, Deserialize)]
pub struct FeedSortKey {
    pub ended_at: DateTime<Utc>,
    pub id: Uuid,
}

impl FeedSortKey {
    pub fn of(post: &FeedPost) -> Self {
        Self { ended_at: post.workout.fields.ended_at, id: post.workout.id }
    }
}
