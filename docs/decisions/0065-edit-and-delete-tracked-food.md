# 0065: Edit and delete tracked food

- **Date:** 2026-12-10
- **Status:** Accepted

## Context

Tracked food ([0046](0046-food-endpoints-and-tracked-food-entries.md)) could be added but not corrected or removed, neither in the app nor through the MCP server ([0057](0057-mcp-server.md)). The REST endpoints and the sync already support both.

## Decision

- **What can change:** the amount and the time. To change the food itself, delete the entry and track the other food.
- **A new amount scales the entry's own values** (new amount / old amount). The food data is not read again, so the entry keeps the values it was tracked with, and editing works offline and after the food was removed.
- **App:** tapping a row of the timeline opens the "Edit Food" sheet with amount in grams, time, "Cancel", "Done", and "Delete Food" with a confirmation. Swiping a row to the left deletes it without confirmation ([0019](0019-save-in-toolbar-swipe-to-delete-title-case.md)). To support swiping, the Nutrition page is a `List`.
- **MCP:** the tools `update_tracked_food` (entry id, optional amount, optional time) and `delete_tracked_food` (entry id). Entry ids come from `get_food_day`.

## Consequences

- No new REST endpoints, so the OpenAPI spec and the Bruno collection stay as they are.
- The edit sheet has no servings unit, because an entry doesn't store the serving size.
