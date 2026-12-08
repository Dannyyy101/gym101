use std::sync::Arc;

use axum::extract::{FromRef, FromRequestParts};
use axum::http::HeaderMap;
use axum::http::header::AUTHORIZATION;
use axum::http::request::Parts;
use sqlx::PgPool;
use uuid::Uuid;

use super::verifier::TokenVerifier;
use crate::error::ApiError;
use crate::users;

/// The signed-in user of a request. Taking it as a handler argument makes the endpoint require
/// a valid access token (`Authorization: Bearer <token>`).
pub struct AuthUser {
    pub user_id: Uuid,
}

impl<S> FromRequestParts<S> for AuthUser
where
    S: Send + Sync,
    PgPool: FromRef<S>,
    Arc<TokenVerifier>: FromRef<S>,
{
    type Rejection = ApiError;

    async fn from_request_parts(parts: &mut Parts, state: &S) -> Result<Self, Self::Rejection> {
        let token = bearer_token(&parts.headers).ok_or(ApiError::Unauthorized)?;
        let zitadel_user_id = Arc::<TokenVerifier>::from_ref(state).verify(token).await?;
        let user_id = users::repository::ensure(&PgPool::from_ref(state), &zitadel_user_id).await?;
        Ok(AuthUser { user_id })
    }
}

/// The token of an `Authorization: Bearer <token>` header. The scheme is case-insensitive.
fn bearer_token(headers: &HeaderMap) -> Option<&str> {
    let value = headers.get(AUTHORIZATION)?.to_str().ok()?;
    let (scheme, token) = value.split_once(' ')?;
    scheme.eq_ignore_ascii_case("bearer").then_some(token.trim())
}
