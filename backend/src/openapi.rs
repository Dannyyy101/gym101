use utoipa::OpenApi;

use crate::router::api_router;

/// Top-level information of the OpenAPI spec. The endpoints are added by the router.
#[derive(OpenApi)]
#[openapi(
    info(title = "gym101 API"),
    servers((url = "http://localhost:8080", description = "Local development"))
)]
pub struct ApiDoc;

/// The complete OpenAPI spec, generated from the Rust code.
pub fn spec() -> utoipa::openapi::OpenApi {
    let (_, spec) = api_router().split_for_parts();
    spec
}
