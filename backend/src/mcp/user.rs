use axum::http::request::Parts;
use rmcp::ErrorData;
use rmcp::handler::server::common::{AsRequestContext, FromContextPart};
use uuid::Uuid;

/// The signed-in user of an MCP request. The MCP handler checks the access token and adds it to
/// the HTTP request; taking it as a tool argument makes the tool act on this user's data.
#[derive(Clone, Copy)]
pub struct McpUser {
    pub user_id: Uuid,
}

impl<C: AsRequestContext> FromContextPart<C> for McpUser {
    fn from_context_part(context: &mut C) -> Result<Self, ErrorData> {
        context
            .as_request_context()
            .extensions
            .get::<Parts>()
            .and_then(|parts| parts.extensions.get::<McpUser>())
            .copied()
            .ok_or_else(|| ErrorData::internal_error("the request has no signed-in user", None))
    }
}
