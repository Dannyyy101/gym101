-- Per-user change log for the sync (decision 0021).

DO $$
BEGIN
    IF EXISTS (SELECT 1 FROM exercises WHERE user_id IS NULL) THEN
        RAISE EXCEPTION 'exercises without owner: run scripts/assign-unowned-exercises.sql first';
    END IF;
END $$;

ALTER TABLE exercises ALTER COLUMN user_id SET NOT NULL;
CREATE INDEX exercises_user_name_id_idx ON exercises (user_id, name, id);

-- One row per synced record with its latest version. Deleting a record keeps its row here as a
-- tombstone (deleted = true), so clients learn about the delete.
CREATE TABLE sync_changes (
    user_id UUID NOT NULL REFERENCES users (id),
    entity_type TEXT NOT NULL,
    entity_id UUID NOT NULL,
    version BIGINT NOT NULL,
    deleted BOOLEAN NOT NULL,
    PRIMARY KEY (entity_type, entity_id)
);
CREATE INDEX sync_changes_user_version_idx ON sync_changes (user_id, version);

INSERT INTO sync_changes (user_id, entity_type, entity_id, version, deleted)
SELECT user_id, 'exercise', id, version, deleted_at IS NOT NULL
FROM exercises;
