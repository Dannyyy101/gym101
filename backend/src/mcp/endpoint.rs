use std::sync::Arc;

use axum::body::Body;
use axum::extract::Request;
use axum::http::Uri;
use axum::response::{IntoResponse, Response};
use rmcp::transport::streamable_http_server::session::never::NeverSessionManager;
use rmcp::transport::streamable_http_server::{StreamableHttpServerConfig, StreamableHttpService};
use sqlx::PgPool;

use super::challenge;
use super::metadata::{ProtectedResourceMetadata, metadata_url};
use super::server::Gym101Mcp;
use super::user::McpUser;
use crate::config::Config;

/// The MCP endpoint: the MCP server of the rmcp SDK and how clients sign in to it.
#[derive(Clone)]
pub struct McpEndpoint {
    service: StreamableHttpService<Gym101Mcp, NeverSessionManager>,
    metadata: ProtectedResourceMetadata,
    metadata_url: String,
}

impl McpEndpoint {
    pub fn new(pool: PgPool, config: &Config) -> Self {
        Self {
            service: service(pool, config),
            metadata: ProtectedResourceMetadata::new(config),
            metadata_url: metadata_url(config),
        }
    }

    /// Answers an MCP request of the signed-in user.
    pub async fn serve(&self, user: McpUser, mut request: Request) -> Response {
        request.extensions_mut().insert(user);
        self.service.handle(request).await.map(Body::new).into_response()
    }

    /// The `401` for a request without a valid access token.
    pub fn unauthorized(&self) -> Response {
        challenge::unauthorized(&self.metadata_url)
    }

    pub fn metadata(&self) -> &ProtectedResourceMetadata {
        &self.metadata
    }
}

/// Stateless Streamable HTTP: every request is answered on its own, with a JSON response, so
/// nothing is kept between requests and any instance of the backend can answer.
fn service(pool: PgPool, config: &Config) -> StreamableHttpService<Gym101Mcp, NeverSessionManager> {
    let tools = Gym101Mcp::tools();
    let server_config = StreamableHttpServerConfig::default()
        .with_legacy_session_mode(false)
        .with_json_response(true)
        .with_allowed_hosts([public_host(config)]);
    StreamableHttpService::new(
        move || Ok(Gym101Mcp::new(pool.clone(), tools.clone())),
        Arc::new(NeverSessionManager::default()),
        server_config,
    )
}

/// Host of the public URL. Requests for other hosts are rejected (protection against DNS
/// rebinding).
fn public_host(config: &Config) -> String {
    let uri: Uri = config.public_url.parse().expect("PUBLIC_URL must be a valid URL");
    uri.host().expect("PUBLIC_URL must contain a host").to_owned()
}
