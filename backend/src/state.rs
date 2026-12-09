use std::sync::Arc;

use axum::extract::FromRef;
use sqlx::PgPool;

use crate::auth::verifier::TokenVerifier;
use crate::mcp::endpoint::McpEndpoint;
use crate::users::picture_hosts::PictureHosts;

/// Shared state of all handlers. Handlers extract the part they need (`State<PgPool>`).
#[derive(Clone, FromRef)]
pub struct AppState {
    pub pool: PgPool,
    pub verifier: Arc<TokenVerifier>,
    pub picture_hosts: PictureHosts,
    pub mcp: McpEndpoint,
}
