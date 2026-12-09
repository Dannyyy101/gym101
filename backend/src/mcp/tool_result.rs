use rmcp::ErrorData;
use rmcp::model::{CallToolResult, ContentBlock};
use serde::Serialize;

use crate::error::ApiError;

/// The result of a tool: the value as JSON, or the error for the assistant to read. Errors the
/// assistant can fix (invalid arguments, unknown ids) are tool errors with a message; failures of
/// the server are protocol errors.
pub fn tool_result<T: Serialize>(result: Result<T, ApiError>) -> Result<CallToolResult, ErrorData> {
    match result {
        Ok(value) => Ok(CallToolResult::success(vec![ContentBlock::json(value)?])),
        Err(error) => tool_error(error),
    }
}

fn tool_error(error: ApiError) -> Result<CallToolResult, ErrorData> {
    let message = match error {
        ApiError::NotFound => "not found".to_owned(),
        ApiError::AlreadyExists => "already exists".to_owned(),
        ApiError::Forbidden(message) | ApiError::Invalid(message) => message,
        ApiError::Rejected { message, .. } => message,
        ApiError::DatabaseUnavailable => return Err(ErrorData::internal_error("database unavailable", None)),
        _ => return Err(ErrorData::internal_error("internal error", None)),
    };
    Ok(CallToolResult::error(vec![ContentBlock::text(message)]))
}
