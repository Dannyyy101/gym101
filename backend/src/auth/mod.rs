//! Sign-in through Zitadel (decision 0022): checks the JWT access tokens Zitadel issues and
//! maps them to gym101 users.

pub mod error;
pub mod extractor;
pub mod keys;
pub mod verifier;
