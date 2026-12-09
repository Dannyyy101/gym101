//! Loads an Open Food Facts CSV export into the `foods` table (decision 0045).

mod columns;
mod filter;
mod food;
mod parse;
mod reader;
mod store;

use std::path::Path;

use sqlx::PgPool;

use columns::Columns;
use food::ImportedFood;

const BATCH_SIZE: usize = 1000;

/// How an import went.
pub struct Summary {
    pub rows_read: u64,
    pub foods_stored: u64,
}

/// Imports the export at `path`: reads it row by row, keeps the wanted products and stores them
/// in batches.
pub async fn run(pool: &PgPool, path: &Path) -> Result<Summary, Box<dyn std::error::Error>> {
    let mut reader = reader::open(path)?;
    let columns = Columns::from_headers(reader.headers()?)?;
    let mut summary = Summary {
        rows_read: 0,
        foods_stored: 0,
    };
    let mut batch: Vec<ImportedFood> = Vec::with_capacity(BATCH_SIZE);
    for row in reader.records() {
        summary.rows_read += 1;
        if let Some(food) = parse::parse_row(&columns, &row?) {
            batch.push(food);
        }
        if batch.len() == BATCH_SIZE {
            summary.foods_stored += store_batch(pool, &mut batch).await?;
        }
    }
    summary.foods_stored += store_batch(pool, &mut batch).await?;
    Ok(summary)
}

/// Stores and empties the batch, returning how many foods it held.
async fn store_batch(pool: &PgPool, batch: &mut Vec<ImportedFood>) -> Result<u64, sqlx::Error> {
    if batch.is_empty() {
        return Ok(0);
    }
    store::upsert(pool, batch).await?;
    let stored = batch.len() as u64;
    batch.clear();
    Ok(stored)
}
