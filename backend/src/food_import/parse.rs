use csv::StringRecord;
use serde_json::{Map, Number, Value};

use super::columns::Columns;
use super::filter;
use super::food::ImportedFood;

/// Turns a row of the export into a food, or `None` if the row is not wanted: not sold in
/// Germany, no usable barcode or name, or missing / implausible energy and macros.
pub fn parse_row(columns: &Columns, row: &StringRecord) -> Option<ImportedFood> {
    if !filter::is_sold_in_germany(text(row, columns.countries)?) {
        return None;
    }
    let barcode = text(row, columns.barcode)?;
    if !filter::is_valid_barcode(barcode) {
        return None;
    }
    let name = text(row, columns.name)?;
    let energy_kcal = number(row, columns.energy_kcal)?;
    let fat = number(row, columns.fat)?;
    let carbohydrates = number(row, columns.carbohydrates)?;
    let protein = number(row, columns.protein)?;
    if !filter::are_plausible_macros(energy_kcal, fat, carbohydrates, protein) {
        return None;
    }
    Some(ImportedFood {
        barcode: barcode.to_string(),
        name: name.to_string(),
        brand: first_brand(text(row, columns.brands)),
        quantity: text(row, columns.quantity).map(str::to_string),
        serving_grams: number(row, columns.serving_quantity).filter(|grams| filter::is_plausible_serving(*grams)),
        image_url: text(row, columns.image_url).map(str::to_string),
        image_small_url: text(row, columns.image_small_url).map(str::to_string),
        energy_kcal,
        fat,
        carbohydrates,
        protein,
        saturated_fat: plausible_number(row, columns.saturated_fat),
        sugars: plausible_number(row, columns.sugars),
        fiber: plausible_number(row, columns.fiber),
        salt: plausible_number(row, columns.salt),
        nutrients: other_nutrients(columns, row),
    })
}

/// The trimmed value of a column, `None` if it is empty.
fn text(row: &StringRecord, position: usize) -> Option<&str> {
    row.get(position)
        .map(str::trim)
        .filter(|value| !value.is_empty())
}

fn number(row: &StringRecord, position: usize) -> Option<f64> {
    text(row, position)?.parse().ok()
}

fn plausible_number(row: &StringRecord, position: usize) -> Option<f64> {
    number(row, position).filter(|value| filter::is_plausible_nutrient(*value))
}

/// `brands` lists several brands separated by commas; the first one is the main brand.
fn first_brand(brands: Option<&str>) -> Option<String> {
    let first = brands?.split(',').next()?.trim();
    (!first.is_empty()).then(|| first.to_string())
}

fn other_nutrients(columns: &Columns, row: &StringRecord) -> Map<String, Value> {
    columns
        .other_nutrients
        .iter()
        .filter_map(|(name, position)| {
            let value = plausible_number(row, *position)?;
            Some((name.clone(), Value::Number(Number::from_f64(value)?)))
        })
        .collect()
}
