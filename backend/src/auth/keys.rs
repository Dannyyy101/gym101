use std::time::{Duration, Instant};

use jsonwebtoken::DecodingKey;
use jsonwebtoken::jwk::JwkSet;
use serde::Deserialize;
use tokio::sync::RwLock;

use super::error::AuthError;

/// Zitadel is asked for its keys at most this often, even for tokens with unknown key ids.
const MIN_FETCH_INTERVAL: Duration = Duration::from_secs(60);

/// The signing keys of the identity provider, fetched from its JWKS endpoint and cached.
/// Keys are fetched lazily, so the server starts while Zitadel is not reachable.
pub struct KeyStore {
    http: reqwest::Client,
    issuer: String,
    cache: RwLock<CachedKeys>,
}

#[derive(Default)]
struct CachedKeys {
    keys: Option<JwkSet>,
    fetched_at: Option<Instant>,
}

/// The part of the OpenID Connect discovery document that is needed here.
#[derive(Deserialize)]
struct Discovery {
    jwks_uri: String,
}

impl KeyStore {
    pub fn new(issuer: &str) -> Self {
        Self { http: reqwest::Client::new(), issuer: issuer.to_owned(), cache: RwLock::default() }
    }

    /// The key with this key id. Fetches the keys again if the id is unknown (Zitadel rotated them).
    pub async fn key(&self, key_id: &str) -> Result<DecodingKey, AuthError> {
        if let Some(key) = self.cached_key(key_id).await {
            return key;
        }
        self.fetch_if_due().await?;
        self.cached_key(key_id).await.unwrap_or(Err(AuthError::InvalidToken))
    }

    /// The cached key with this id, `None` if there is none.
    async fn cached_key(&self, key_id: &str) -> Option<Result<DecodingKey, AuthError>> {
        let cache = self.cache.read().await;
        let jwk = cache.keys.as_ref()?.find(key_id)?;
        Some(DecodingKey::from_jwk(jwk).map_err(|_| AuthError::InvalidToken))
    }

    /// Fetches the keys unless they were fetched less than `MIN_FETCH_INTERVAL` ago.
    async fn fetch_if_due(&self) -> Result<(), AuthError> {
        let mut cache = self.cache.write().await;
        if cache.fetched_at.is_some_and(|fetched_at| fetched_at.elapsed() < MIN_FETCH_INTERVAL) {
            return Ok(());
        }
        cache.fetched_at = Some(Instant::now());
        cache.keys = Some(fetch_keys(&self.http, &self.issuer).await.map_err(|_| AuthError::ProviderUnavailable)?);
        Ok(())
    }
}

/// Reads the JWKS endpoint from the discovery document and fetches the keys from it.
async fn fetch_keys(http: &reqwest::Client, issuer: &str) -> Result<JwkSet, reqwest::Error> {
    let discovery: Discovery = http
        .get(format!("{issuer}/.well-known/openid-configuration"))
        .send()
        .await?
        .error_for_status()?
        .json()
        .await?;
    http.get(discovery.jwks_uri).send().await?.error_for_status()?.json().await
}
