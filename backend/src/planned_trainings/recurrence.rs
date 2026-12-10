//! How a planned training repeats, with the options of the Apple Calendar app. The server only
//! stores and checks the rule; the clients work out the days.

use chrono::NaiveDate;
use serde::{Deserialize, Serialize};
use utoipa::ToSchema;

/// The unit a training repeats in.
#[derive(Clone, Copy, Debug, PartialEq, Eq, Serialize, Deserialize, ToSchema)]
#[serde(rename_all = "snake_case")]
pub enum Frequency {
    Daily,
    Weekly,
    Monthly,
    Yearly,
}

/// Which of the matching days of a month is meant.
#[derive(Clone, Copy, Debug, PartialEq, Eq, Serialize, Deserialize, ToSchema)]
#[serde(rename_all = "snake_case")]
pub enum OrdinalPosition {
    First,
    Second,
    Third,
    Fourth,
    Fifth,
    NextToLast,
    Last,
}

/// The kind of day an ordinal counts.
#[derive(Clone, Copy, Debug, PartialEq, Eq, Serialize, Deserialize, ToSchema)]
#[serde(rename_all = "snake_case")]
pub enum OrdinalDay {
    Monday,
    Tuesday,
    Wednesday,
    Thursday,
    Friday,
    Saturday,
    Sunday,
    /// Any day.
    Day,
    /// Monday to Friday.
    Weekday,
    /// Saturday or Sunday.
    WeekendDay,
}

/// A day like "the second Tuesday" or "the last weekday" of a month.
#[derive(Clone, Copy, Debug, Serialize, Deserialize, ToSchema)]
pub struct Ordinal {
    #[schema(schema_with = crate::openapi::open_enum::<OrdinalPosition>)]
    pub position: OrdinalPosition,
    #[schema(schema_with = crate::openapi::open_enum::<OrdinalDay>)]
    pub day: OrdinalDay,
}

/// The repeat rule of a series. An empty list means: as the start date of the series.
#[derive(Clone, Debug, Serialize, Deserialize, ToSchema)]
pub struct Recurrence {
    #[schema(schema_with = crate::openapi::open_enum::<Frequency>)]
    pub frequency: Frequency,
    /// Every how many days, weeks, months or years. Weeks start on Monday.
    #[schema(minimum = 1, maximum = 999)]
    pub interval: i32,
    /// For `weekly`: the weekdays, 1 (Monday) to 7 (Sunday).
    #[serde(default)]
    pub weekdays: Vec<i32>,
    /// For `monthly`: the days of the month, 1 to 31. Months without such a day are skipped.
    #[serde(default)]
    pub days_of_month: Vec<i32>,
    /// For `yearly`: the months, 1 to 12.
    #[serde(default)]
    pub months: Vec<i32>,
    /// For `monthly` and `yearly`: the day of the month by position instead of by number.
    #[schema(nullable = false)]
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub ordinal: Option<Ordinal>,
    /// Last day the series may occur on. Missing for a series without end.
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub until: Option<NaiveDate>,
}
