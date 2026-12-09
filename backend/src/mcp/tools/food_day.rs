//! The tracked food of one day in the user's time zone, with the day's totals.

use chrono::{DateTime, Days, NaiveDate, NaiveTime, Offset, TimeZone, Utc};
use chrono_tz::Tz;
use serde::Serialize;
use sqlx::PgPool;
use uuid::Uuid;

use crate::error::ApiError;
use crate::food_entries::model::{FoodEntry, FoodEntryFields, FoodEntryRange, FoodEntrySortKey};
use crate::food_entries::repository;
use crate::pagination::PageRequest;

/// Entries are read in pages of this size until all of the day are there.
const PAGE_SIZE: i64 = 100;

/// The food of one day.
#[derive(Serialize)]
pub struct FoodDay {
    pub date: NaiveDate,
    pub time_zone: String,
    pub entries: Vec<FoodEntry>,
    pub totals: NutritionTotals,
}

/// Sums of the entries of a day. Values an entry doesn't have count as 0.
#[derive(Default, Serialize)]
pub struct NutritionTotals {
    pub energy_kcal: f64,
    pub fat: f64,
    pub carbohydrates: f64,
    pub protein: f64,
    pub saturated_fat: f64,
    pub sugars: f64,
    pub fiber: f64,
    pub salt: f64,
}

/// The user's entries of `date` in `time_zone` (an IANA name) and their totals.
pub async fn food_day(pool: &PgPool, user_id: Uuid, date: NaiveDate, time_zone: &str) -> Result<FoodDay, ApiError> {
    let zone: Tz = time_zone
        .parse()
        .map_err(|_| ApiError::Invalid(format!("unknown time zone {time_zone}")))?;
    let entries = entries_between(pool, user_id, &day_range(date, zone)?).await?;
    let totals = totals(&entries);
    Ok(FoodDay { date, time_zone: time_zone.to_owned(), entries, totals })
}

/// From the start of the day to the start of the next day.
fn day_range(date: NaiveDate, zone: Tz) -> Result<FoodEntryRange, ApiError> {
    let next_date = date
        .checked_add_days(Days::new(1))
        .ok_or_else(|| ApiError::Invalid("date is out of range".to_owned()))?;
    Ok(FoodEntryRange { from: Some(start_of_day(date, zone)), to: Some(start_of_day(next_date, zone)) })
}

/// Midnight of the day in the time zone. If a clock change skips midnight, the day starts at the
/// change.
fn start_of_day(date: NaiveDate, zone: Tz) -> DateTime<Utc> {
    let midnight = date.and_time(NaiveTime::MIN);
    match zone.from_local_datetime(&midnight).earliest() {
        Some(start) => start.with_timezone(&Utc),
        None => {
            let offset_before = zone.offset_from_utc_datetime(&(midnight - Days::new(1))).fix();
            Utc.from_utc_datetime(&(midnight - offset_before))
        }
    }
}

/// All of the user's entries in the range, earliest first.
async fn entries_between(pool: &PgPool, user_id: Uuid, range: &FoodEntryRange) -> Result<Vec<FoodEntry>, sqlx::Error> {
    let mut entries = Vec::new();
    let mut after = None;
    loop {
        let page = PageRequest { limit: PAGE_SIZE, after };
        let mut fetched = repository::list(pool, user_id, range, &page).await?;
        let has_more = fetched.len() as i64 > PAGE_SIZE;
        fetched.truncate(PAGE_SIZE as usize);
        after = fetched.last().map(FoodEntrySortKey::of);
        entries.append(&mut fetched);
        if !has_more {
            return Ok(entries);
        }
    }
}

fn totals(entries: &[FoodEntry]) -> NutritionTotals {
    entries.iter().fold(NutritionTotals::default(), |totals, entry| totals.plus(&entry.fields))
}

impl NutritionTotals {
    fn plus(self, entry: &FoodEntryFields) -> Self {
        Self {
            energy_kcal: self.energy_kcal + entry.energy_kcal,
            fat: self.fat + entry.fat,
            carbohydrates: self.carbohydrates + entry.carbohydrates,
            protein: self.protein + entry.protein,
            saturated_fat: self.saturated_fat + entry.saturated_fat.unwrap_or(0.0),
            sugars: self.sugars + entry.sugars.unwrap_or(0.0),
            fiber: self.fiber + entry.fiber.unwrap_or(0.0),
            salt: self.salt + entry.salt.unwrap_or(0.0),
        }
    }
}
