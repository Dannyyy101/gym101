use serde::Deserialize;
use utoipa::IntoParams;

use super::cursor::Cursor;
use crate::error::ApiError;

const DEFAULT_LIMIT: i64 = 100;
const MAX_LIMIT: i64 = 500;

/// Query parameters of the change feed.
#[derive(Deserialize, IntoParams)]
#[into_params(parameter_in = Query)]
pub struct ChangesParams {
    /// `next_cursor` of the previous response. Leave it out to read from the start.
    pub cursor: Option<String>,
    /// Maximum number of changes to return, 1 to 500. Defaults to 100.
    #[param(minimum = 1, maximum = 500)]
    pub limit: Option<i64>,
}

/// Validated change feed parameters.
pub struct ChangesRequest {
    pub cursor: Cursor,
    pub limit: i64,
}

impl ChangesParams {
    /// Applies the defaults and checks the ranges.
    pub fn validate(&self) -> Result<ChangesRequest, ApiError> {
        Ok(ChangesRequest {
            cursor: validate_cursor(self.cursor.as_deref().unwrap_or(""))?,
            limit: validate_limit(self.limit.unwrap_or(DEFAULT_LIMIT))?,
        })
    }
}

impl ChangesRequest {
    /// Number of changes to fetch: one more than the limit, to know whether more exist.
    pub fn fetch_limit(&self) -> i64 {
        self.limit + 1
    }
}

fn validate_cursor(text: &str) -> Result<Cursor, ApiError> {
    Cursor::parse(text).ok_or_else(|| ApiError::Invalid("cursor is invalid".to_owned()))
}

fn validate_limit(limit: i64) -> Result<i64, ApiError> {
    if !(1..=MAX_LIMIT).contains(&limit) {
        return Err(ApiError::Invalid(format!("limit must be between 1 and {MAX_LIMIT}")));
    }
    Ok(limit)
}
