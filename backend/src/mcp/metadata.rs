use serde::Serialize;
use utoipa::ToSchema;

use crate::config::Config;

/// Path of the MCP endpoint.
pub const MCP_PATH: &str = "/mcp";

/// Path of the protected resource metadata of the MCP endpoint (RFC 9728: the well-known path
/// followed by the path of the resource).
pub const METADATA_PATH: &str = "/.well-known/oauth-protected-resource/mcp";

/// Scopes MCP clients ask Zitadel for: `openid` (Zitadel needs it), `offline_access` (refresh
/// tokens, so the assistant stays signed in).
const SCOPES: [&str; 2] = ["openid", "offline_access"];

/// Protected resource metadata of the MCP endpoint (RFC 9728). It tells MCP clients which
/// authorization server signs users in for it: Zitadel.
#[derive(Clone, Serialize, ToSchema)]
#[schema(example = json!({
    "resource": "https://gym101-api.project101.tech/mcp",
    "authorization_servers": ["https://auth.project101.tech"],
    "scopes_supported": ["openid", "offline_access"],
    "bearer_methods_supported": ["header"],
    "resource_name": "gym101"
}))]
pub struct ProtectedResourceMetadata {
    /// URL of the MCP endpoint.
    pub resource: String,
    /// Issuers that sign users in for the endpoint.
    pub authorization_servers: Vec<String>,
    pub scopes_supported: Vec<String>,
    /// How the access token is sent: in the `Authorization` header.
    pub bearer_methods_supported: Vec<String>,
    pub resource_name: String,
}

impl ProtectedResourceMetadata {
    pub fn new(config: &Config) -> Self {
        Self {
            resource: format!("{}{MCP_PATH}", config.public_url),
            authorization_servers: vec![config.auth_issuer.clone()],
            scopes_supported: SCOPES.map(str::to_owned).to_vec(),
            bearer_methods_supported: vec!["header".to_owned()],
            resource_name: "gym101".to_owned(),
        }
    }
}

/// Public URL of the metadata, sent to clients in the `401` challenge.
pub fn metadata_url(config: &Config) -> String {
    format!("{}{METADATA_PATH}", config.public_url)
}
