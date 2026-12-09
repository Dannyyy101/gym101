use schemars::JsonSchema;
use serde::Deserialize;

use crate::pagination::PageParams;

/// Pagination arguments of the list tools, like the query parameters of the list endpoints.
#[derive(Deserialize, JsonSchema)]
pub struct PageArgs {
    /// Maximum number of items to return, 1 to 100. Defaults to 50.
    pub limit: Option<i64>,
    /// `next_cursor` of the previous page. Omit it for the first page.
    pub cursor: Option<String>,
}

impl From<PageArgs> for PageParams {
    fn from(args: PageArgs) -> Self {
        PageParams { limit: args.limit, cursor: args.cursor }
    }
}
