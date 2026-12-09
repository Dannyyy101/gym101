use super::model::FoodEntryFields;
use crate::error::ApiError;

/// Checks the editable fields of a food entry. The food is not checked: foods are reference data
/// that may be refreshed at any time (decision 0046).
pub fn validate(fields: &FoodEntryFields) -> Result<(), ApiError> {
    validate_name(&fields.name)?;
    validate_amount(fields.amount_grams)?;
    validate_nutrients(fields)
}

fn validate_name(name: &str) -> Result<(), ApiError> {
    if name.trim().is_empty() {
        return Err(ApiError::Invalid("name must not be empty".to_owned()));
    }
    Ok(())
}

fn validate_amount(amount_grams: f64) -> Result<(), ApiError> {
    if !amount_grams.is_finite() || amount_grams <= 0.0 {
        return Err(ApiError::Invalid("amount_grams must be more than 0".to_owned()));
    }
    Ok(())
}

fn validate_nutrients(fields: &FoodEntryFields) -> Result<(), ApiError> {
    let required = [fields.energy_kcal, fields.fat, fields.carbohydrates, fields.protein];
    let optional = [fields.saturated_fat, fields.sugars, fields.fiber, fields.salt];
    let all_valid = required.into_iter().chain(optional.into_iter().flatten()).all(|amount| amount.is_finite() && amount >= 0.0);
    if !all_valid {
        return Err(ApiError::Invalid("nutrient values must not be negative".to_owned()));
    }
    Ok(())
}
