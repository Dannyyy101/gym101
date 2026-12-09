//! MCP server (decision 0057): lets AI assistants such as Claude read and change a user's gym101
//! data, signed in as that user through Zitadel.

pub mod challenge;
pub mod endpoint;
pub mod handlers;
pub mod metadata;
pub mod server;
pub mod tool_result;
pub mod tools;
pub mod user;
