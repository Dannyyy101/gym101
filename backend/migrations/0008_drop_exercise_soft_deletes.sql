-- Contract step of 0007: deletes now live in sync_changes, so deleted exercises are removed and
-- the soft-delete column goes away. Its partial index is dropped with it.
DELETE FROM exercise_body_parts
WHERE exercise_id IN (SELECT id FROM exercises WHERE deleted_at IS NOT NULL);
DELETE FROM exercises WHERE deleted_at IS NOT NULL;
ALTER TABLE exercises DROP COLUMN deleted_at;
