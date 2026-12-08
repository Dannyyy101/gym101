use gym101_backend::config::Config;
use gym101_backend::{database, router};

#[tokio::main]
async fn main() {
    let config = Config::from_env();
    let pool = database::connect(&config.database_url);
    database::migrate(&pool).await.expect("failed to run database migrations");
    let app = router::router(pool);

    let listener = tokio::net::TcpListener::bind(config.address())
        .await
        .expect("failed to bind address");

    axum::serve(listener, app).await.expect("server error");
}
