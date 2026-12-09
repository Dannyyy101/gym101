use super::picture_hosts::PictureHosts;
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

/// The longest picture URL.
const MAX_PICTURE_URL_LENGTH: usize = 2048;

/// Checks a profile picture URL: an `https` URL on one of the allowed hosts.
pub fn validate_picture_url(picture_url: &str, hosts: &PictureHosts) -> Result<(), ApiError> {
    if picture_url.len() > MAX_PICTURE_URL_LENGTH || !is_allowed_picture_url(picture_url, hosts) {
        return Err(ApiError::Invalid(
            "picture_url must be an https URL of a Google or sign-in profile picture, at most 2048 characters".to_owned(),
        ));
    }
    Ok(())
}

fn is_allowed_picture_url(picture_url: &str, hosts: &PictureHosts) -> bool {
    let Ok(url) = reqwest::Url::parse(picture_url) else { return false };
    url.scheme() == "https" && url.host_str().is_some_and(|host| hosts.allows(host))
}

fn is_username_text(text: &str) -> bool {
    text.chars().all(|c| c.is_ascii_lowercase() || c.is_ascii_digit() || c == '_')
}
