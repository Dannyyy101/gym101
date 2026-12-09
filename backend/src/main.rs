use std::sync::Arc;

use gym101_backend::auth::verifier::TokenVerifier;
use gym101_backend::config::Config;
use gym101_backend::mcp::endpoint::McpEndpoint;
use gym101_backend::state::AppState;
use gym101_backend::users::picture_hosts::PictureHosts;
use gym101_backend::{database, router};

#[tokio::main]
async fn main() {
    let config = Config::from_env();
    let pool = database::connect(&config.database_url);
    database::migrate(&pool).await.expect("failed to run database migrations");
    let verifier = Arc::new(TokenVerifier::new(&config.auth_issuer, &config.auth_audience));
    let picture_hosts = PictureHosts::new(&config.auth_issuer);
    let mcp = McpEndpoint::new(pool.clone(), &config);
    let app = router::router(AppState { pool, verifier, picture_hosts, mcp });

    let listener = tokio::net::TcpListener::bind(config.address())
        .await
        .expect("failed to bind address");

    axum::serve(listener, app).await.expect("server error");
}
