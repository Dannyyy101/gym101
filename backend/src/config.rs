use std::env;
use std::net::SocketAddr;

const DEFAULT_PORT: u16 = 8080;

/// Server configuration, read from environment variables.
pub struct Config {
    pub database_url: String,
    pub port: u16,
    /// Issuer of the access tokens: the Zitadel instance (`https://auth.project101.tech`).
    pub auth_issuer: String,
    /// Audience the access tokens must have: the id of the gym101 project in Zitadel.
    pub auth_audience: String,
}

impl Config {
    /// Reads `DATABASE_URL`, `AUTH_ISSUER`, `AUTH_AUDIENCE` (required) and `PORT` (optional,
    /// default 8080).
    pub fn from_env() -> Self {
        Self {
            database_url: env::var("DATABASE_URL").expect("DATABASE_URL must be set"),
            port: port_from_env(),
            auth_issuer: env::var("AUTH_ISSUER").expect("AUTH_ISSUER must be set"),
            auth_audience: env::var("AUTH_AUDIENCE").expect("AUTH_AUDIENCE must be set"),
        }
    }

    /// Address the server listens on: all interfaces on the configured port.
    pub fn address(&self) -> SocketAddr {
        SocketAddr::from(([0, 0, 0, 0], self.port))
    }
}

fn port_from_env() -> u16 {
    env::var("PORT")
        .map(|port| port.parse().expect("PORT must be a valid port number"))
        .unwrap_or(DEFAULT_PORT)
}
