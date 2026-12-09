use std::collections::HashMap;

use sqlx::{AssertSqlSafe, FromRow, PgConnection, PgPool};
use uuid::Uuid;

use super::model::{FeedPost, FeedSortKey, ReactionCount};
use crate::pagination::PageRequest;
use crate::users::model::UserSummary;
use crate::workouts;

/// The users whose workouts the user `$1` sees: the user and their friends. Only constants like
/// this may be put into SQL with `format!` (wrapped in `AssertSqlSafe`); values are always bound
/// as parameters.
const VISIBLE_AUTHORS: &str = "visible_authors AS (
        SELECT $1::uuid AS id
        UNION ALL
        SELECT CASE WHEN requester_id = $1 THEN addressee_id ELSE requester_id END
        FROM friendships
        WHERE status = 'accepted' AND $1 IN (requester_id, addressee_id)
    )";

/// The visible workouts with their authors. Authors without a username don't take part.
const VISIBLE_WORKOUTS: &str = "workouts w
     JOIN visible_authors a ON a.id = w.creator_id
     JOIN users u ON u.id = w.creator_id AND u.username IS NOT NULL";

/// A workout in the feed before its details, likes and reactions are loaded.
#[derive(FromRow)]
pub struct PostEntry {
    workout_id: Uuid,
    #[sqlx(flatten)]
    author: UserSummary,
}

#[derive(FromRow)]
struct LikeRow {
    workout_id: Uuid,
    count: i64,
    liked: bool,
}

#[derive(FromRow)]
struct ReactionRow {
    workout_id: Uuid,
    emoji: String,
    count: i64,
    own: bool,
}

/// The likes of one workout.
#[derive(Default)]
struct Likes {
    count: i64,
    liked: bool,
}

/// The reactions of one workout, most used first.
#[derive(Default)]
struct Reactions {
    counts: Vec<ReactionCount>,
    own: Option<String>,
}

/// The workouts the user sees after `page.after`, newest end first. Fetches `page.fetch_limit()`
/// items.
pub async fn list_entries(
    pool: &PgPool,
    user_id: Uuid,
    page: &PageRequest<FeedSortKey>,
) -> Result<Vec<PostEntry>, sqlx::Error> {
    let sql = format!(
        "WITH {VISIBLE_AUTHORS}
         SELECT w.id AS workout_id, u.id, u.username, u.picture_url
         FROM {VISIBLE_WORKOUTS}
         WHERE $2::timestamptz IS NULL OR (w.ended_at, w.id) < ($2::timestamptz, $3::uuid)
         ORDER BY w.ended_at DESC, w.id DESC
         LIMIT $4"
    );
    sqlx::query_as(AssertSqlSafe(sql))
        .bind(user_id)
        .bind(page.after.as_ref().map(|after| after.ended_at))
        .bind(page.after.as_ref().map(|after| after.id))
        .bind(page.fetch_limit())
        .fetch_all(pool)
        .await
}

/// Number of workouts the user sees.
pub async fn count(pool: &PgPool, user_id: Uuid) -> Result<i64, sqlx::Error> {
    let sql = format!("WITH {VISIBLE_AUTHORS} SELECT COUNT(*) FROM {VISIBLE_WORKOUTS}");
    sqlx::query_scalar(AssertSqlSafe(sql)).bind(user_id).fetch_one(pool).await
}

/// The workout with this id, if the user sees it.
pub async fn find_entry(pool: &PgPool, user_id: Uuid, workout_id: Uuid) -> Result<Option<PostEntry>, sqlx::Error> {
    let sql = format!(
        "WITH {VISIBLE_AUTHORS}
         SELECT w.id AS workout_id, u.id, u.username, u.picture_url
         FROM {VISIBLE_WORKOUTS}
         WHERE w.id = $2"
    );
    sqlx::query_as(AssertSqlSafe(sql))
        .bind(user_id)
        .bind(workout_id)
        .fetch_optional(pool)
        .await
}

/// Likes the workout. Liking it again changes nothing.
pub async fn like(pool: &PgPool, user_id: Uuid, workout_id: Uuid) -> Result<(), sqlx::Error> {
    sqlx::query("INSERT INTO workout_likes (workout_id, user_id) VALUES ($1, $2) ON CONFLICT DO NOTHING")
        .bind(workout_id)
        .bind(user_id)
        .execute(pool)
        .await?;
    Ok(())
}

/// Removes the user's like of the workout, if there is one.
pub async fn unlike(pool: &PgPool, user_id: Uuid, workout_id: Uuid) -> Result<(), sqlx::Error> {
    sqlx::query("DELETE FROM workout_likes WHERE workout_id = $1 AND user_id = $2")
        .bind(workout_id)
        .bind(user_id)
        .execute(pool)
        .await?;
    Ok(())
}

/// Sets the user's reaction to the workout, replacing their previous one.
pub async fn set_reaction(pool: &PgPool, user_id: Uuid, workout_id: Uuid, emoji: &str) -> Result<(), sqlx::Error> {
    sqlx::query(
        "INSERT INTO workout_reactions (workout_id, user_id, emoji) VALUES ($1, $2, $3)
         ON CONFLICT (workout_id, user_id) DO UPDATE SET emoji = EXCLUDED.emoji",
    )
    .bind(workout_id)
    .bind(user_id)
    .bind(emoji)
    .execute(pool)
    .await?;
    Ok(())
}

/// Removes the user's reaction to the workout, if there is one.
pub async fn remove_reaction(pool: &PgPool, user_id: Uuid, workout_id: Uuid) -> Result<(), sqlx::Error> {
    sqlx::query("DELETE FROM workout_reactions WHERE workout_id = $1 AND user_id = $2")
        .bind(workout_id)
        .bind(user_id)
        .execute(pool)
        .await?;
    Ok(())
}

/// Turns entries into posts as the user sees them, keeping their order. Entries whose workout
/// was deleted in the meantime are left out.
pub async fn load_posts(pool: &PgPool, user_id: Uuid, entries: Vec<PostEntry>) -> Result<Vec<FeedPost>, sqlx::Error> {
    let ids: Vec<Uuid> = entries.iter().map(|entry| entry.workout_id).collect();
    let mut conn = pool.acquire().await?;
    let mut workouts = workouts::repository::get_many(&mut conn, &ids).await?;
    let mut likes = select_likes(&mut conn, user_id, &ids).await?;
    let mut reactions = select_reactions(&mut conn, user_id, &ids).await?;
    Ok(entries
        .into_iter()
        .filter_map(|entry| {
            let workout = workouts.remove(&entry.workout_id)?;
            let likes = likes.remove(&entry.workout_id).unwrap_or_default();
            let reactions = reactions.remove(&entry.workout_id).unwrap_or_default();
            Some(build_post(entry.author, workout, likes, reactions))
        })
        .collect())
}

/// The likes of the given workouts, by workout id. Workouts without likes are missing.
async fn select_likes(conn: &mut PgConnection, user_id: Uuid, workout_ids: &[Uuid]) -> Result<HashMap<Uuid, Likes>, sqlx::Error> {
    let rows: Vec<LikeRow> = sqlx::query_as(
        "SELECT workout_id, COUNT(*) AS count, BOOL_OR(user_id = $2) AS liked
         FROM workout_likes
         WHERE workout_id = ANY($1)
         GROUP BY workout_id",
    )
    .bind(workout_ids)
    .bind(user_id)
    .fetch_all(conn)
    .await?;
    Ok(rows.into_iter().map(|row| (row.workout_id, Likes { count: row.count, liked: row.liked })).collect())
}

/// The reactions of the given workouts, by workout id. Workouts without reactions are missing.
async fn select_reactions(
    conn: &mut PgConnection,
    user_id: Uuid,
    workout_ids: &[Uuid],
) -> Result<HashMap<Uuid, Reactions>, sqlx::Error> {
    let rows: Vec<ReactionRow> = sqlx::query_as(
        "SELECT workout_id, emoji, COUNT(*) AS count, BOOL_OR(user_id = $2) AS own
         FROM workout_reactions
         WHERE workout_id = ANY($1)
         GROUP BY workout_id, emoji
         ORDER BY workout_id, COUNT(*) DESC, MIN(created_at), emoji",
    )
    .bind(workout_ids)
    .bind(user_id)
    .fetch_all(conn)
    .await?;
    Ok(group_reactions(rows))
}

/// The reaction rows grouped by workout id. Keeps the order of the rows.
fn group_reactions(rows: Vec<ReactionRow>) -> HashMap<Uuid, Reactions> {
    let mut grouped: HashMap<Uuid, Reactions> = HashMap::new();
    for row in rows {
        let reactions = grouped.entry(row.workout_id).or_default();
        if row.own {
            reactions.own = Some(row.emoji.clone());
        }
        reactions.counts.push(ReactionCount { emoji: row.emoji, count: row.count });
    }
    grouped
}

fn build_post(author: UserSummary, workout: workouts::model::Workout, likes: Likes, reactions: Reactions) -> FeedPost {
    FeedPost {
        author,
        workout,
        like_count: likes.count,
        liked: likes.liked,
        reactions: reactions.counts,
        own_reaction: reactions.own,
    }
}
