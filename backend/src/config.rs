use std::env;
use std::net::SocketAddr;

const DEFAULT_PORT: u16 = 8080;

/// Server configuration, read from environment variables.
pub struct Config {
    pub database_url: String,
    pub port: u16,
}

impl Config {
    /// Reads `DATABASE_URL` (required) and `PORT` (optional, default 8080).
    pub fn from_env() -> Self {
        Self {
            database_url: env::var("DATABASE_URL").expect("DATABASE_URL must be set"),
            port: port_from_env(),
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
