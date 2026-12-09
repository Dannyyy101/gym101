//! Loads an Open Food Facts CSV export (`.csv` or `.csv.gz`) into the `foods` table.
//!
//! Usage: `DATABASE_URL=... cargo run --release --bin import_foods -- <export file>`
//!
//! The migrations must have been applied, which the server does at startup.

use std::env;
use std::path::PathBuf;
use std::process::ExitCode;

use gym101_backend::{database, food_import};

#[tokio::main]
async fn main() -> ExitCode {
    let Some(path) = env::args().nth(1).map(PathBuf::from) else {
        eprintln!("usage: import_foods <export file>");
        return ExitCode::FAILURE;
    };
    let database_url = env::var("DATABASE_URL").expect("DATABASE_URL must be set");
    let pool = database::connect(&database_url);
    match food_import::run(&pool, &path).await {
        Ok(summary) => {
            println!(
                "read {} rows, stored {} foods",
                summary.rows_read, summary.foods_stored
            );
            ExitCode::SUCCESS
        }
        Err(error) => {
            eprintln!("import failed: {error}");
            ExitCode::FAILURE
        }
    }
}
