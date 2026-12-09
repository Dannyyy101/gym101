use axum::Json;
use axum::extract::{Request, State};
use axum::response::{IntoResponse, Response};

use super::endpoint::McpEndpoint;
use super::metadata::ProtectedResourceMetadata;
use super::user::McpUser;
use crate::auth::extractor::AuthUser;
use crate::error::ApiError;

/// MCP
///
/// The MCP server (Model Context Protocol, Streamable HTTP, stateless): JSON-RPC requests of an
/// AI assistant, answered as the signed-in user. Without a valid token, `WWW-Authenticate` points
/// to the protected resource metadata.
#[utoipa::path(
    post,
    path = "/mcp",
    tag = "mcp",
    params(
        ("Accept" = String, Header, description = "MCP clients accept JSON and event streams",
            example = "application/json, text/event-stream"),
    ),
    request_body(
        content = Object,
        description = "A JSON-RPC message of the MCP protocol",
        example = json!({ "jsonrpc": "2.0", "id": 1, "method": "tools/list" })
    ),
    responses(
        (status = 200, description = "The JSON-RPC response", body = Object),
        (status = 202, description = "A notification was accepted"),
        (status = 406, description = "The client does not accept JSON and event streams"),
    )
)]
pub async fn mcp(State(endpoint): State<McpEndpoint>, user: Result<AuthUser, ApiError>, request: Request) -> Response {
    match user {
        Ok(user) => endpoint.serve(McpUser { user_id: user.user_id }, request).await,
        Err(ApiError::Unauthorized) => endpoint.unauthorized(),
        Err(error) => error.into_response(),
    }
}

/// Get MCP protected resource metadata
///
/// Tells MCP clients that users sign in to the MCP endpoint through Zitadel (RFC 9728). Needs no
/// token.
#[utoipa::path(
    get,
    path = "/.well-known/oauth-protected-resource/mcp",
    tag = "mcp",
    security(()),
    responses((status = 200, description = "The metadata", body = ProtectedResourceMetadata))
)]
pub async fn protected_resource_metadata(State(endpoint): State<McpEndpoint>) -> Json<ProtectedResourceMetadata> {
    Json(endpoint.metadata().clone())
}
