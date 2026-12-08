//! Cursor pagination: each page ends with a cursor pointing at its last item, and the
//! next page continues right after it. Inserts and deletes between requests never cause
//! items to be repeated or skipped.

use base64::Engine;
use base64::engine::general_purpose::URL_SAFE_NO_PAD;
use serde::de::DeserializeOwned;
use serde::{Deserialize, Serialize};
use utoipa::{IntoParams, ToSchema};

use crate::error::ApiError;

const DEFAULT_LIMIT: i64 = 50;
const MAX_LIMIT: i64 = 100;

/// Query parameters of a paginated list.
#[derive(Deserialize, IntoParams)]
#[into_params(parameter_in = Query)]
pub struct PageParams {
    /// Maximum number of items to return, 1 to 100. Defaults to 50.
    #[param(minimum = 1, maximum = 100)]
    pub limit: Option<i64>,
    /// `next_cursor` of the previous page. Omit it for the first page.
    pub cursor: Option<String>,
}

/// Validated pagination parameters.
pub struct PageRequest<K> {
    pub limit: i64,
    /// Sort key of the last item of the previous page, `None` for the first page.
    pub after: Option<K>,
}

impl PageParams {
    /// Applies the default limit, checks its range, and decodes the cursor.
    pub fn validate<K: DeserializeOwned>(&self) -> Result<PageRequest<K>, ApiError> {
        Ok(PageRequest {
            limit: validate_limit(self.limit.unwrap_or(DEFAULT_LIMIT))?,
            after: self.cursor.as_deref().map(decode_cursor).transpose()?,
        })
    }
}

impl<K> PageRequest<K> {
    /// Number of items to fetch: one more than the limit, to know whether another page exists.
    pub fn fetch_limit(&self) -> i64 {
        self.limit + 1
    }
}

/// One page of a list.
#[derive(Serialize, ToSchema)]
pub struct Page<T> {
    pub items: Vec<T>,
    /// Cursor for the next page, `null` on the last page.
    pub next_cursor: Option<String>,
    /// Total number of items across all pages.
    pub total: i64,
}

impl<T> Page<T> {
    /// Builds a page from items fetched with `PageRequest::fetch_limit`.
    /// `sort_key` returns the key the list is ordered by.
    pub fn from_fetched<K: Serialize>(mut items: Vec<T>, limit: i64, total: i64, sort_key: impl Fn(&T) -> K) -> Self {
        let has_more = items.len() as i64 > limit;
        items.truncate(limit as usize);
        let next_cursor = next_cursor(&items, has_more, sort_key);
        Page { items, next_cursor, total }
    }
}

fn next_cursor<T, K: Serialize>(items: &[T], has_more: bool, sort_key: impl Fn(&T) -> K) -> Option<String> {
    if !has_more {
        return None;
    }
    items.last().map(|last| encode_cursor(&sort_key(last)))
}

fn validate_limit(limit: i64) -> Result<i64, ApiError> {
    if !(1..=MAX_LIMIT).contains(&limit) {
        return Err(ApiError::Invalid(format!("limit must be between 1 and {MAX_LIMIT}")));
    }
    Ok(limit)
}

fn encode_cursor<K: Serialize>(key: &K) -> String {
    let json = serde_json::to_vec(key).expect("sort key is always serializable");
    URL_SAFE_NO_PAD.encode(json)
}

fn decode_cursor<K: DeserializeOwned>(cursor: &str) -> Result<K, ApiError> {
    let invalid = || ApiError::Invalid("cursor is invalid".to_owned());
    let json = URL_SAFE_NO_PAD.decode(cursor).map_err(|_| invalid())?;
    serde_json::from_slice(&json).map_err(|_| invalid())
}
