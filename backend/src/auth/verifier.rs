use jsonwebtoken::{Algorithm, Validation, decode, decode_header};
use serde::Deserialize;

use super::error::AuthError;
use super::keys::KeyStore;

/// The claims gym101 reads from an access token. Issuer, audience, and expiry are checked by
/// the validation.
#[derive(Deserialize)]
struct Claims {
    sub: String,
}

/// Checks the JWT access tokens issued by Zitadel.
pub struct TokenVerifier {
    keys: KeyStore,
    validation: Validation,
}

impl TokenVerifier {
    /// `audience` is the id of the gym101 project in Zitadel.
    pub fn new(issuer: &str, audience: &str) -> Self {
        Self { keys: KeyStore::new(issuer), validation: validation(issuer, audience) }
    }

    /// Checks signature, issuer, audience, and expiry. Returns the Zitadel user id (`sub`).
    pub async fn verify(&self, token: &str) -> Result<String, AuthError> {
        let header = decode_header(token).map_err(|_| AuthError::InvalidToken)?;
        let key_id = header.kid.ok_or(AuthError::InvalidToken)?;
        let key = self.keys.key(&key_id).await?;
        let data = decode::<Claims>(token, &key, &self.validation).map_err(|_| AuthError::InvalidToken)?;
        Ok(data.claims.sub)
    }
}

/// Zitadel signs with RS256. Tokens are accepted up to 60 seconds outside their lifetime
/// (clock differences).
fn validation(issuer: &str, audience: &str) -> Validation {
    let mut validation = Validation::new(Algorithm::RS256);
    validation.set_issuer(&[issuer]);
    validation.set_audience(&[audience]);
    validation.set_required_spec_claims(&["exp", "iss", "aud", "sub"]);
    validation.validate_nbf = true;
    validation.leeway = 60;
    validation
}
