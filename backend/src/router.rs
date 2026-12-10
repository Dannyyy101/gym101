use axum::Router;
use utoipa::OpenApi;
use utoipa_axum::router::OpenApiRouter;
use utoipa_axum::routes;

use crate::categories;
use crate::error::ApiError;
use crate::exercises::handlers;
use crate::feed;
use crate::food_entries;
use crate::foods;
use crate::friendships;
use crate::health;
use crate::mcp;
use crate::openapi::ApiDoc;
use crate::state::AppState;
use crate::sync;
use crate::training_invitations;
use crate::users;
use crate::workout_templates;
use crate::workouts;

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
        .routes(routes!(users::handlers::set_username))
        .routes(routes!(users::handlers::set_picture))
        .routes(routes!(users::handlers::search_users))
        .routes(routes!(friendships::handlers::send_friend_request))
        .routes(routes!(friendships::handlers::list_incoming_requests))
        .routes(routes!(friendships::handlers::list_outgoing_requests))
        .routes(routes!(friendships::handlers::accept_friend_request))
        .routes(routes!(friendships::handlers::delete_friend_request))
        .routes(routes!(friendships::handlers::list_friends))
        .routes(routes!(friendships::handlers::delete_friend))
        .routes(routes!(
            workout_templates::handlers::create_workout_template,
            workout_templates::handlers::list_workout_templates
        ))
        .routes(routes!(
            workout_templates::handlers::get_workout_template,
            workout_templates::handlers::update_workout_template,
            workout_templates::handlers::delete_workout_template
        ))
        .routes(routes!(
            training_invitations::handlers::invite_friend,
            training_invitations::handlers::withdraw_invitation
        ))
        .routes(routes!(training_invitations::handlers::list_invitees))
        .routes(routes!(training_invitations::handlers::list_received_invitations))
        .routes(routes!(training_invitations::handlers::respond_to_invitation))
        .routes(routes!(foods::handlers::search_foods))
        .routes(routes!(foods::handlers::get_food_by_barcode))
        .routes(routes!(foods::handlers::get_food))
        .routes(routes!(food_entries::handlers::create_food_entry, food_entries::handlers::list_food_entries))
        .routes(routes!(
            food_entries::handlers::get_food_entry,
            food_entries::handlers::update_food_entry,
            food_entries::handlers::delete_food_entry
        ))
        .routes(routes!(workouts::handlers::create_workout, workouts::handlers::list_workouts))
        .routes(routes!(
            workouts::handlers::get_workout,
            workouts::handlers::update_workout,
            workouts::handlers::delete_workout
        ))
        .routes(routes!(feed::handlers::list_feed))
        .routes(routes!(feed::handlers::like_workout, feed::handlers::unlike_workout))
        .routes(routes!(feed::handlers::react_to_workout, feed::handlers::remove_reaction))
        .routes(routes!(mcp::handlers::mcp))
        .routes(routes!(mcp::handlers::protected_resource_metadata))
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
