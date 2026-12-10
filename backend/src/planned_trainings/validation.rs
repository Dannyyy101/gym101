use std::collections::HashSet;

use super::model::{OccurrenceException, PlannedTrainingFields};
use super::recurrence::{Frequency, Recurrence};
use crate::error::ApiError;

const MAX_INTERVAL: i32 = 999;

/// Most single occurrences of one series that may be changed or removed.
const MAX_EXCEPTIONS: usize = 1000;

/// Checks the editable fields of a planned training. The referenced template is not checked: it
/// may be deleted at any time.
pub fn validate(fields: &PlannedTrainingFields) -> Result<(), ApiError> {
    if let Some(recurrence) = &fields.recurrence {
        validate_interval(recurrence)?;
        validate_values(recurrence)?;
        validate_options(recurrence)?;
        validate_end(fields, recurrence)?;
    }
    validate_exceptions(fields)
}

fn validate_interval(recurrence: &Recurrence) -> Result<(), ApiError> {
    ensure((1..=MAX_INTERVAL).contains(&recurrence.interval), "interval must be between 1 and 999")
}

fn validate_values(recurrence: &Recurrence) -> Result<(), ApiError> {
    let in_range = recurrence.weekdays.iter().all(|day| (1..=7).contains(day))
        && recurrence.days_of_month.iter().all(|day| (1..=31).contains(day))
        && recurrence.months.iter().all(|month| (1..=12).contains(month));
    ensure(in_range, "weekdays, days_of_month or months are out of range")
}

/// Each option belongs to certain frequencies.
fn validate_options(recurrence: &Recurrence) -> Result<(), ApiError> {
    let frequency = recurrence.frequency;
    let weekdays_fit = recurrence.weekdays.is_empty() || frequency == Frequency::Weekly;
    let days_fit = recurrence.days_of_month.is_empty() || frequency == Frequency::Monthly;
    let months_fit = recurrence.months.is_empty() || frequency == Frequency::Yearly;
    let ordinal_fits = recurrence.ordinal.is_none()
        || (matches!(frequency, Frequency::Monthly | Frequency::Yearly) && recurrence.days_of_month.is_empty());
    ensure(weekdays_fit && days_fit && months_fit && ordinal_fits, "the repeat options don't fit the frequency")
}

fn validate_end(fields: &PlannedTrainingFields, recurrence: &Recurrence) -> Result<(), ApiError> {
    ensure(recurrence.until.is_none_or(|until| until >= fields.date), "until must not be before date")
}

fn validate_exceptions(fields: &PlannedTrainingFields) -> Result<(), ApiError> {
    ensure(fields.recurrence.is_some() || fields.exceptions.is_empty(), "only a series has exceptions")?;
    ensure(fields.exceptions.len() <= MAX_EXCEPTIONS, "too many exceptions")?;
    ensure(has_unique_dates(&fields.exceptions), "every occurrence may only have one exception")
}

fn has_unique_dates(exceptions: &[OccurrenceException]) -> bool {
    let mut dates = HashSet::new();
    exceptions.iter().all(|exception| dates.insert(exception.date))
}

fn ensure(valid: bool, message: &str) -> Result<(), ApiError> {
    if valid { Ok(()) } else { Err(ApiError::Invalid(message.to_owned())) }
}
