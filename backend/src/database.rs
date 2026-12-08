use std::time::Duration;

use sqlx::PgPool;
use sqlx::postgres::PgPoolOptions;

/// How long a request waits for a database connection before failing.
const ACQUIRE_TIMEOUT: Duration = Duration::from_secs(2);

/// Creates the connection pool. Connections are opened lazily, so the server
/// starts even while the database is not reachable yet.
pub fn connect(database_url: &str) -> PgPool {
    PgPoolOptions::new()
        .acquire_timeout(ACQUIRE_TIMEOUT)
        .connect_lazy(database_url)
        .expect("DATABASE_URL is not a valid Postgres URL")
}

/// Applies all pending migrations from `migrations/`.
pub async fn migrate(pool: &PgPool) -> Result<(), sqlx::migrate::MigrateError> {
    sqlx::migrate!().run(pool).await
}
