use crate::error::ApiError;

const MIN_LENGTH: usize = 3;
const MAX_LENGTH: usize = 20;

/// The shortest search text. Prevents listing everyone with a single letter.
const MIN_QUERY_LENGTH: usize = 2;

/// Checks a username: 3 to 20 lowercase letters, digits or underscores.
pub fn validate_username(username: &str) -> Result<(), ApiError> {
    if !(MIN_LENGTH..=MAX_LENGTH).contains(&username.len()) || !is_username_text(username) {
        return Err(ApiError::Invalid(
            "username must be 3 to 20 characters: lowercase letters, digits and underscores".to_owned(),
        ));
    }
    Ok(())
}

/// Checks the text a user search starts with.
pub fn validate_search_query(query: &str) -> Result<(), ApiError> {
    if query.len() < MIN_QUERY_LENGTH || query.len() > MAX_LENGTH || !is_username_text(query) {
        return Err(ApiError::Invalid(
            "query must be 2 to 20 characters: lowercase letters, digits and underscores".to_owned(),
        ));
    }
    Ok(())
}

fn is_username_text(text: &str) -> bool {
    text.chars().all(|c| c.is_ascii_lowercase() || c.is_ascii_digit() || c == '_')
}
