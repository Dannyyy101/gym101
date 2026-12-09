use super::model::FoodSearchParams;
use crate::error::ApiError;

const DEFAULT_LIMIT: i64 = 20;
const MAX_LIMIT: i64 = 50;
const MIN_QUERY_CHARS: usize = 2;

/// A checked food search.
pub struct FoodSearch {
    /// Lower-case search text, trimmed.
    pub text: String,
    /// `text` as a `LIKE` pattern matching it anywhere.
    pub pattern: String,
    pub limit: i64,
}

impl FoodSearchParams {
    /// Trims and lower-cases the query, checks its length and the limit.
    pub fn validate(&self) -> Result<FoodSearch, ApiError> {
        let text = self.query.trim().to_lowercase();
        if text.chars().count() < MIN_QUERY_CHARS {
            return Err(ApiError::Invalid(format!("query must have at least {MIN_QUERY_CHARS} characters")));
        }
        let limit = self.limit.unwrap_or(DEFAULT_LIMIT);
        if !(1..=MAX_LIMIT).contains(&limit) {
            return Err(ApiError::Invalid(format!("limit must be between 1 and {MAX_LIMIT}")));
        }
        Ok(FoodSearch { pattern: like_pattern(&text), text, limit })
    }
}

/// A `LIKE` pattern matching the text anywhere, with the wildcards of the text escaped.
fn like_pattern(text: &str) -> String {
    let escaped = text.replace('\\', "\\\\").replace('%', "\\%").replace('_', "\\_");
    format!("%{escaped}%")
}
