use axum::Json;
use axum::extract::rejection::{JsonRejection, PathRejection, QueryRejection};
use axum::http::StatusCode;
use axum::http::header::WWW_AUTHENTICATE;
use axum::response::{IntoResponse, Response};
use serde::Serialize;
use utoipa::ToSchema;

/// Postgres error code for a unique constraint violation.
const UNIQUE_VIOLATION: &str = "23505";

/// Error body returned by every failing request.
#[derive(Serialize, ToSchema)]
pub struct ErrorResponse {
    pub message: String,
}

/// Errors a request can fail with.
pub enum ApiError {
    NotFound,
    MethodNotAllowed,
    /// The access token is missing or invalid.
    Unauthorized,
    /// The access token could not be checked because Zitadel is not reachable.
    AuthProviderUnavailable,
    AlreadyExists,
    /// The user may not do this (e.g. delete an exercise someone else created).
    Forbidden(String),
    Invalid(String),
    /// The request could not be read (malformed JSON, invalid path or query parameter, …).
    Rejected { status: StatusCode, message: String },
    DatabaseUnavailable,
    Internal,
}

impl IntoResponse for ApiError {
    fn into_response(self) -> Response {
        let challenge = matches!(self, ApiError::Unauthorized);
        let (status, message) = status_and_message(self);
        let mut response = (status, Json(ErrorResponse { message })).into_response();
        if challenge {
            response.headers_mut().insert(WWW_AUTHENTICATE, "Bearer".parse().expect("valid header value"));
        }
        response
    }
}

fn status_and_message(error: ApiError) -> (StatusCode, String) {
    match error {
        ApiError::NotFound => (StatusCode::NOT_FOUND, "not found".to_owned()),
        ApiError::MethodNotAllowed => (StatusCode::METHOD_NOT_ALLOWED, "method not allowed".to_owned()),
        ApiError::Unauthorized => (StatusCode::UNAUTHORIZED, "missing or invalid access token".to_owned()),
        ApiError::AuthProviderUnavailable => {
            (StatusCode::SERVICE_UNAVAILABLE, "sign-in service unavailable".to_owned())
        }
        ApiError::AlreadyExists => (StatusCode::CONFLICT, "already exists".to_owned()),
        ApiError::Forbidden(message) => (StatusCode::FORBIDDEN, message),
        ApiError::Invalid(message) => (StatusCode::UNPROCESSABLE_ENTITY, message),
        ApiError::Rejected { status, message } => (status, message),
        ApiError::DatabaseUnavailable => (StatusCode::SERVICE_UNAVAILABLE, "database unavailable".to_owned()),
        ApiError::Internal => (StatusCode::INTERNAL_SERVER_ERROR, "internal error".to_owned()),
    }
}

impl From<sqlx::Error> for ApiError {
    fn from(error: sqlx::Error) -> Self {
        if is_unique_violation(&error) {
            ApiError::AlreadyExists
        } else {
            ApiError::Internal
        }
    }
}

fn is_unique_violation(error: &sqlx::Error) -> bool {
    error
        .as_database_error()
        .and_then(|error| error.code())
        .is_some_and(|code| code == UNIQUE_VIOLATION)
}

impl From<JsonRejection> for ApiError {
    fn from(rejection: JsonRejection) -> Self {
        ApiError::Rejected { status: rejection.status(), message: rejection.body_text() }
    }
}

impl From<PathRejection> for ApiError {
    fn from(rejection: PathRejection) -> Self {
        ApiError::Rejected { status: rejection.status(), message: rejection.body_text() }
    }
}

impl From<QueryRejection> for ApiError {
    fn from(rejection: QueryRejection) -> Self {
        ApiError::Rejected { status: rejection.status(), message: rejection.body_text() }
    }
}
