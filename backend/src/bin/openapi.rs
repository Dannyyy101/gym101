//! Prints the OpenAPI spec of the backend as JSON to stdout.

fn main() {
    let spec = gym101_backend::openapi::spec()
        .to_pretty_json()
        .expect("failed to serialize OpenAPI spec");
    println!("{spec}");
}
