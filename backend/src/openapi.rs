use utoipa::openapi::path::Operation;
use utoipa::openapi::schema::{AnyOfBuilder, ObjectBuilder, Schema, Type};
use utoipa::openapi::security::{HttpAuthScheme, HttpBuilder, SecurityRequirement, SecurityScheme};
use utoipa::openapi::{ContentBuilder, Ref, ResponseBuilder};
use utoipa::{Modify, OpenApi, ToSchema};

use crate::exercises::model::{BodyPart, Equipment, TrackingType};
use crate::planned_trainings::recurrence::{Frequency, OrdinalDay, OrdinalPosition};
use crate::set_side::SetSide;
use crate::sync::entity_type::EntityType;
use crate::sync::push::PushOutcome;
use crate::training_invitations::model::InvitationStatus;
use crate::workouts::endurance::{EnduranceLocation, EnduranceSport};

use crate::router::api_router;

/// Top-level information of the OpenAPI spec. The endpoints are added by the router.
#[derive(OpenApi)]
#[openapi(
    info(title = "gym101 API"),
    servers((url = "http://localhost:8080", description = "Local development")),
    components(schemas(
        BodyPart,
        Equipment,
        TrackingType,
        SetSide,
        EntityType,
        PushOutcome,
        Frequency,
        OrdinalPosition,
        OrdinalDay,
        InvitationStatus,
        EnduranceSport,
        EnduranceLocation
    )),
    modifiers(&BearerAuth)
)]
pub struct ApiDoc;

/// Name of the security scheme every endpoint requires unless it opts out with `security(())`.
const BEARER_AUTH: &str = "bearerAuth";

/// Every endpoint requires a Zitadel access token (decision 0022).
struct BearerAuth;

impl Modify for BearerAuth {
    fn modify(&self, openapi: &mut utoipa::openapi::OpenApi) {
        let scheme = HttpBuilder::new()
            .scheme(HttpAuthScheme::Bearer)
            .bearer_format("JWT")
            .description(Some("Access token issued by Zitadel (https://auth.project101.tech) for the gym101 project."))
            .build();
        openapi
            .components
            .get_or_insert_with(Default::default)
            .add_security_scheme(BEARER_AUTH, SecurityScheme::Http(scheme));
        openapi.security = Some(vec![SecurityRequirement::new(BEARER_AUTH, Vec::<String>::new())]);
    }
}

/// The complete OpenAPI spec, generated from the Rust code.
pub fn spec() -> utoipa::openapi::OpenApi {
    let (_, mut spec) = api_router().split_for_parts();
    add_unauthorized_responses(&mut spec);
    spec
}

/// Documents the `401` response on every endpoint that requires a token, so no endpoint can
/// forget it.
fn add_unauthorized_responses(spec: &mut utoipa::openapi::OpenApi) {
    for item in spec.paths.paths.values_mut() {
        let operations = [&mut item.get, &mut item.put, &mut item.post, &mut item.delete, &mut item.patch];
        for operation in operations.into_iter().flatten() {
            if requires_token(operation) {
                add_unauthorized_response(operation);
            }
        }
    }
}

/// Whether the operation uses the global requirement. `security(())` on an endpoint opts out.
fn requires_token(operation: &Operation) -> bool {
    operation.security.is_none()
}

fn add_unauthorized_response(operation: &mut Operation) {
    let content = ContentBuilder::new().schema(Some(Ref::from_schema_name("ErrorResponse"))).build();
    let response = ResponseBuilder::new()
        .description("Missing or invalid access token")
        .content("application/json", content)
        .build();
    operation.responses.responses.insert("401".to_owned(), response.into());
}

/// Schema of an enum field that may get new values later: one of the known values, or any
/// other string. Clients must handle values they don't know (decision 0001). The server
/// itself still only accepts the known values.
pub fn open_enum<T: ToSchema>() -> Schema {
    AnyOfBuilder::new()
        .item(Ref::from_schema_name(T::name()))
        .item(ObjectBuilder::new().schema_type(Type::String))
        .into()
}
