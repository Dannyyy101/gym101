use chrono::{DateTime, Utc};
use sqlx::{AssertSqlSafe, FromRow, PgPool};
use uuid::Uuid;

use super::model::{Friend, FriendRequest, FriendRequestSortKey, FriendSortKey};
use crate::pagination::PageRequest;
use crate::users::model::UserSummary;

/// Which of the user's friend requests to list.
#[derive(Clone, Copy)]
pub enum Direction {
    /// Requests sent to the user.
    Incoming,
    /// Requests the user sent.
    Outgoing,
}

impl Direction {
    /// The column of the user and the column of the other user. Only these constants are put
    /// into SQL with `format!`.
    fn columns(self) -> (&'static str, &'static str) {
        match self {
            Direction::Incoming => ("addressee_id", "requester_id"),
            Direction::Outgoing => ("requester_id", "addressee_id"),
        }
    }
}

#[derive(FromRow)]
struct RequestRow {
    id: Uuid,
    user_id: Uuid,
    username: String,
    picture_url: Option<String>,
    created_at: DateTime<Utc>,
}

impl From<RequestRow> for FriendRequest {
    fn from(row: RequestRow) -> Self {
        let user = UserSummary { id: row.user_id, username: row.username, picture_url: row.picture_url };
        FriendRequest { id: row.id, user, created_at: row.created_at }
    }
}

/// Whether the user has picked a username, which they need to take part in friendships.
pub async fn has_username(pool: &PgPool, user_id: Uuid) -> Result<bool, sqlx::Error> {
    sqlx::query_scalar("SELECT username IS NOT NULL FROM users WHERE id = $1")
        .bind(user_id)
        .fetch_one(pool)
        .await
}

/// Whether a user with a username exists. Users without a username can't be found, so they
/// can't be sent a request either.
pub async fn is_findable(pool: &PgPool, user_id: Uuid) -> Result<bool, sqlx::Error> {
    sqlx::query_scalar("SELECT EXISTS (SELECT 1 FROM users WHERE id = $1 AND username IS NOT NULL)")
        .bind(user_id)
        .fetch_one(pool)
        .await
}

/// Creates a friend request. Fails with a unique violation if the two users already have a
/// request or friendship, in either direction.
pub async fn create_request(pool: &PgPool, requester_id: Uuid, addressee_id: Uuid) -> Result<Uuid, sqlx::Error> {
    sqlx::query_scalar("INSERT INTO friendships (requester_id, addressee_id) VALUES ($1, $2) RETURNING id")
        .bind(requester_id)
        .bind(addressee_id)
        .fetch_one(pool)
        .await
}

/// The request with this id, as the user sees it. `None` if it doesn't exist, is answered
/// already, or doesn't involve the user.
pub async fn get_request(pool: &PgPool, user_id: Uuid, id: Uuid) -> Result<Option<FriendRequest>, sqlx::Error> {
    let row: Option<RequestRow> = sqlx::query_as(
        "SELECT f.id, u.id AS user_id, u.username, u.picture_url, f.created_at
         FROM friendships f
         JOIN users u ON u.id = CASE WHEN f.requester_id = $1 THEN f.addressee_id ELSE f.requester_id END
         WHERE f.id = $2 AND f.status = 'pending' AND $1 IN (f.requester_id, f.addressee_id)",
    )
    .bind(user_id)
    .bind(id)
    .fetch_optional(pool)
    .await?;
    Ok(row.map(FriendRequest::from))
}

/// The user's pending requests of one direction after `page.after`, newest first. Fetches
/// `page.fetch_limit()` items.
pub async fn list_requests(
    pool: &PgPool,
    user_id: Uuid,
    direction: Direction,
    page: &PageRequest<FriendRequestSortKey>,
) -> Result<Vec<FriendRequest>, sqlx::Error> {
    let (own, other) = direction.columns();
    let sql = format!(
        "SELECT f.id, u.id AS user_id, u.username, u.picture_url, f.created_at
         FROM friendships f
         JOIN users u ON u.id = f.{other}
         WHERE f.status = 'pending' AND f.{own} = $1
           AND ($2::timestamptz IS NULL OR (f.created_at, f.id) < ($2::timestamptz, $3::uuid))
         ORDER BY f.created_at DESC, f.id DESC
         LIMIT $4"
    );
    let rows: Vec<RequestRow> = sqlx::query_as(AssertSqlSafe(sql))
        .bind(user_id)
        .bind(page.after.as_ref().map(|after| after.created_at))
        .bind(page.after.as_ref().map(|after| after.id))
        .bind(page.fetch_limit())
        .fetch_all(pool)
        .await?;
    Ok(rows.into_iter().map(FriendRequest::from).collect())
}

/// Number of the user's pending requests of one direction.
pub async fn count_requests(pool: &PgPool, user_id: Uuid, direction: Direction) -> Result<i64, sqlx::Error> {
    let (own, _) = direction.columns();
    let sql = format!("SELECT COUNT(*) FROM friendships WHERE status = 'pending' AND {own} = $1");
    sqlx::query_scalar(AssertSqlSafe(sql)).bind(user_id).fetch_one(pool).await
}

/// Accepts a request sent to the user. `false` if there is no such pending request.
pub async fn accept_request(pool: &PgPool, user_id: Uuid, id: Uuid) -> Result<bool, sqlx::Error> {
    let result = sqlx::query(
        "UPDATE friendships SET status = 'accepted' WHERE id = $1 AND addressee_id = $2 AND status = 'pending'",
    )
    .bind(id)
    .bind(user_id)
    .execute(pool)
    .await?;
    Ok(result.rows_affected() == 1)
}

/// Deletes a pending request the user sent or received. `false` if there is no such request.
pub async fn delete_request(pool: &PgPool, user_id: Uuid, id: Uuid) -> Result<bool, sqlx::Error> {
    let result = sqlx::query(
        "DELETE FROM friendships WHERE id = $1 AND status = 'pending' AND $2 IN (requester_id, addressee_id)",
    )
    .bind(id)
    .bind(user_id)
    .execute(pool)
    .await?;
    Ok(result.rows_affected() == 1)
}

/// The friend that became one through this accepted request, as the user sees them.
pub async fn get_friend_of_request(pool: &PgPool, user_id: Uuid, id: Uuid) -> Result<Option<Friend>, sqlx::Error> {
    sqlx::query_as(
        "SELECT u.id, u.username, u.picture_url, f.updated_at AS since
         FROM friendships f
         JOIN users u ON u.id = CASE WHEN f.requester_id = $1 THEN f.addressee_id ELSE f.requester_id END
         WHERE f.id = $2 AND f.status = 'accepted' AND $1 IN (f.requester_id, f.addressee_id)",
    )
    .bind(user_id)
    .bind(id)
    .fetch_optional(pool)
    .await
}

/// The user's friends after `page.after`, ordered by username. Fetches `page.fetch_limit()`
/// items.
pub async fn list_friends(
    pool: &PgPool,
    user_id: Uuid,
    page: &PageRequest<FriendSortKey>,
) -> Result<Vec<Friend>, sqlx::Error> {
    sqlx::query_as(
        "SELECT u.id, u.username, u.picture_url, f.updated_at AS since
         FROM friendships f
         JOIN users u ON u.id = CASE WHEN f.requester_id = $1 THEN f.addressee_id ELSE f.requester_id END
         WHERE f.status = 'accepted' AND $1 IN (f.requester_id, f.addressee_id)
           AND ($2::text IS NULL OR u.username > $2)
         ORDER BY u.username
         LIMIT $3",
    )
    .bind(user_id)
    .bind(page.after.as_ref().map(|after| after.username.as_str()))
    .bind(page.fetch_limit())
    .fetch_all(pool)
    .await
}

/// Number of the user's friends.
pub async fn count_friends(pool: &PgPool, user_id: Uuid) -> Result<i64, sqlx::Error> {
    sqlx::query_scalar(
        "SELECT COUNT(*) FROM friendships WHERE status = 'accepted' AND $1 IN (requester_id, addressee_id)",
    )
    .bind(user_id)
    .fetch_one(pool)
    .await
}

/// Ends the friendship between the user and another user. `false` if they are not friends.
pub async fn delete_friend(pool: &PgPool, user_id: Uuid, friend_id: Uuid) -> Result<bool, sqlx::Error> {
    let result = sqlx::query(
        "DELETE FROM friendships
         WHERE status = 'accepted'
           AND ((requester_id = $1 AND addressee_id = $2) OR (requester_id = $2 AND addressee_id = $1))",
    )
    .bind(user_id)
    .bind(friend_id)
    .execute(pool)
    .await?;
    Ok(result.rows_affected() == 1)
}
