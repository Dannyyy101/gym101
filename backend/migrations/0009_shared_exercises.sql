-- Exercises are shared by all users; synced records belong to a scope instead of a user
-- (decision 0024). Scope keys: 'shared' or 'user:<user id>'.

ALTER TABLE sync_changes ADD COLUMN scope TEXT;
UPDATE sync_changes
SET scope = CASE WHEN entity_type = 'exercise' THEN 'shared' ELSE 'user:' || user_id END;
ALTER TABLE sync_changes ALTER COLUMN scope SET NOT NULL;
DROP INDEX sync_changes_user_version_idx;
ALTER TABLE sync_changes DROP COLUMN user_id;
CREATE INDEX sync_changes_scope_version_idx ON sync_changes (scope, version);

DROP INDEX exercises_user_name_id_idx;
ALTER TABLE exercises DROP COLUMN user_id;
CREATE INDEX exercises_name_id_idx ON exercises (name, id);
