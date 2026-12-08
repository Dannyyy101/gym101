# 0007: Categories in their own table

- **Date:** 2026-12-08
- **Status:** Accepted
- **Supersedes:** the `category` enum of [0006](0006-exercises-crud.md)

## Context

[0006](0006-exercises-crud.md) modeled the category of an exercise as a fixed enum (`strength`). Categories should be data in their own table instead.

## Decision

- **Table:** `categories` with `id` (UUID), `name`, and, like every synced record, `version` and `deleted_at`.
- **Initial data:** migration `0002_create_categories.sql` creates "Strength training" with the fixed id `544e6387-d4e0-4f1d-ad8b-f747cfab85ad` and converts existing exercises to it.
- **Exercises:** reference their category with `category_id` (foreign key). Creating or updating an exercise with a category that doesn't exist or is deleted returns `422`.
- **Endpoints:** only `GET /categories` (all non-deleted categories, ordered by name). New categories are added through migrations.
- **API change:** the exercise field `category` is replaced by `category_id`. This breaks the compatibility rules of [0001](0001-backend-and-sync.md), which is acceptable because no app version uses the API yet. The rules apply from the first app release that uses the API.

## Consequences

- Category names can change without affecting exercises.
- Adding a category is a migration, not a code change.
