use rmcp::handler::server::router::tool::ToolRouter;
use rmcp::{ServerHandler, tool_handler};
use sqlx::PgPool;

/// The MCP server of gym101. A new one answers every request (stateless); the tools are the
/// same for all.
#[derive(Clone)]
pub struct Gym101Mcp {
    pub(super) pool: PgPool,
    tool_router: ToolRouter<Self>,
}

impl Gym101Mcp {
    pub fn new(pool: PgPool, tool_router: ToolRouter<Self>) -> Self {
        Self { pool, tool_router }
    }

    /// All tools of the server.
    pub fn tools() -> ToolRouter<Self> {
        Self::food_tools() + Self::food_change_tools() + Self::training_tools() + Self::template_tools()
    }
}

/// `instructions` is what the assistant is told about the server when it connects.
#[tool_handler(
    router = self.tool_router,
    name = "gym101",
    instructions = "gym101 is a strength training and nutrition app. These tools read and change the data of the \
        signed-in user: tracked food, workouts, workout templates, and the exercises all users share. Ids come \
        from the other tools, e.g. exercise ids from list_exercises and food ids from search_foods."
)]
impl ServerHandler for Gym101Mcp {}
