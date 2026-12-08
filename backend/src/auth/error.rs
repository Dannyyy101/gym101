use crate::error::ApiError;

/// Why a request could not be authenticated.
#[derive(Debug)]
pub enum AuthError {
    /// No token, or a token that is malformed, expired, or not issued for gym101.
    InvalidToken,
    /// The signing keys could not be fetched from Zitadel.
    ProviderUnavailable,
}

impl From<AuthError> for ApiError {
    fn from(error: AuthError) -> Self {
        match error {
            AuthError::InvalidToken => ApiError::Unauthorized,
            AuthError::ProviderUnavailable => ApiError::AuthProviderUnavailable,
        }
    }
}
