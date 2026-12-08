use axum::Json;
use axum::extract::rejection::{JsonRejection, PathRejection, QueryRejection};
use axum::http::StatusCode;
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
    AlreadyExists,
    Invalid(String),
    /// The request could not be read (malformed JSON, invalid path or query parameter, …).
    Rejected { status: StatusCode, message: String },
    DatabaseUnavailable,
    Internal,
}

impl IntoResponse for ApiError {
    fn into_response(self) -> Response {
        let (status, message) = status_and_message(self);
        (status, Json(ErrorResponse { message })).into_response()
    }
}

fn status_and_message(error: ApiError) -> (StatusCode, String) {
    match error {
        ApiError::NotFound => (StatusCode::NOT_FOUND, "not found".to_owned()),
        ApiError::MethodNotAllowed => (StatusCode::METHOD_NOT_ALLOWED, "method not allowed".to_owned()),
        ApiError::AlreadyExists => (StatusCode::CONFLICT, "already exists".to_owned()),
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
