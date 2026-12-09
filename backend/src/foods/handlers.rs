use axum::Json;
use axum::extract::State;
use sqlx::PgPool;
use uuid::Uuid;

use super::model::{Food, FoodSearchParams};
use super::repository;
use crate::auth::extractor::AuthUser;
use crate::error::{ApiError, ErrorResponse};
use crate::extract::{PathParams, QueryParams};

/// Search foods
///
/// Returns the foods whose name or brand matches the query, most similar first. Tolerates typos.
/// Not paginated: refine the query instead.
#[utoipa::path(
    get,
    path = "/foods",
    tag = "foods",
    params(FoodSearchParams),
    responses(
        (status = 200, description = "The matching foods", body = Vec<Food>),
        (status = 422, description = "Invalid parameters", body = ErrorResponse),
    )
)]
pub async fn search_foods(
    State(pool): State<PgPool>,
    _user: AuthUser,
    QueryParams(params): QueryParams<FoodSearchParams>,
) -> Result<Json<Vec<Food>>, ApiError> {
    let search = params.validate()?;
    Ok(Json(repository::search(&pool, &search).await?))
}

/// Get food by barcode
///
/// Returns the food with this barcode.
#[utoipa::path(
    get,
    path = "/foods/barcode/{barcode}",
    tag = "foods",
    params(("barcode" = String, Path, description = "EAN or UPC code", example = "4001724819950")),
    responses(
        (status = 200, description = "The food", body = Food),
        (status = 404, description = "No food has this barcode", body = ErrorResponse),
    )
)]
pub async fn get_food_by_barcode(
    State(pool): State<PgPool>,
    _user: AuthUser,
    PathParams(barcode): PathParams<String>,
) -> Result<Json<Food>, ApiError> {
    let food = repository::get_by_barcode(&pool, &barcode).await?.ok_or(ApiError::NotFound)?;
    Ok(Json(food))
}

/// Get food
///
/// Returns one food with all its nutrients.
#[utoipa::path(
    get,
    path = "/foods/{id}",
    tag = "foods",
    params(("id" = Uuid, Path, description = "Food id", example = "0f6c3b1e-9a4d-4c7e-8b2a-5d1e7f9a3c6b")),
    responses(
        (status = 200, description = "The food", body = Food),
        (status = 404, description = "Food not found", body = ErrorResponse),
    )
)]
pub async fn get_food(
    State(pool): State<PgPool>,
    _user: AuthUser,
    PathParams(id): PathParams<Uuid>,
) -> Result<Json<Food>, ApiError> {
    let food = repository::get(&pool, id).await?.ok_or(ApiError::NotFound)?;
    Ok(Json(food))
}
