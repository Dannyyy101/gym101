use axum::http::HeaderValue;
use axum::http::header::WWW_AUTHENTICATE;
use axum::response::{IntoResponse, Response};

use crate::error::ApiError;

/// The `401` of the MCP endpoint. Like every `401` of the API, plus the URL of the protected
/// resource metadata in `WWW-Authenticate`, where MCP clients find out how to sign in
/// (MCP authorization, RFC 9728).
pub fn unauthorized(metadata_url: &str) -> Response {
    let mut response = ApiError::Unauthorized.into_response();
    let challenge = format!("Bearer resource_metadata=\"{metadata_url}\"");
    let value = HeaderValue::from_str(&challenge).expect("the public URL is a valid header value");
    response.headers_mut().insert(WWW_AUTHENTICATE, value);
    response
}
