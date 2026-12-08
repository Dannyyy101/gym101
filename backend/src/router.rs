use axum::Router;
use utoipa::OpenApi;
use utoipa_axum::router::OpenApiRouter;
use utoipa_axum::routes;

use crate::categories;
use crate::error::ApiError;
use crate::exercises::handlers;
use crate::health;
use crate::openapi::ApiDoc;
use crate::state::AppState;
use crate::sync;
use crate::users;

/// All routes of the server, together with their OpenAPI documentation.
pub fn api_router() -> OpenApiRouter<AppState> {
    OpenApiRouter::with_openapi(ApiDoc::openapi())
        .routes(routes!(health::health))
        .routes(routes!(categories::handlers::list_categories))
        .routes(routes!(handlers::create_exercise, handlers::list_exercises))
        .routes(routes!(handlers::get_exercise, handlers::update_exercise, handlers::delete_exercise))
        .routes(routes!(sync::handlers::sync_changes))
        .routes(routes!(sync::handlers::push_changes))
        .routes(routes!(users::handlers::get_me))
}

/// The server's router, ready to serve.
pub fn router(state: AppState) -> Router {
    let (router, _) = api_router().split_for_parts();
    router
        .fallback(not_found)
        .method_not_allowed_fallback(method_not_allowed)
        .with_state(state)
}

async fn not_found() -> ApiError {
    ApiError::NotFound
}

async fn method_not_allowed() -> ApiError {
    ApiError::MethodNotAllowed
}
