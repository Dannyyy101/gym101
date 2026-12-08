-- Keeps updated_at current on every update. Used by every table with records.
CREATE FUNCTION set_updated_at() RETURNS trigger AS $$
BEGIN
    NEW.updated_at = now();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Timestamps on every record.
ALTER TABLE categories
    ADD COLUMN created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    ADD COLUMN updated_at TIMESTAMPTZ NOT NULL DEFAULT now();
CREATE TRIGGER categories_set_updated_at BEFORE UPDATE ON categories
    FOR EACH ROW EXECUTE FUNCTION set_updated_at();

ALTER TABLE exercises
    ADD COLUMN created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    ADD COLUMN updated_at TIMESTAMPTZ NOT NULL DEFAULT now();
CREATE TRIGGER exercises_set_updated_at BEFORE UPDATE ON exercises
    FOR EACH ROW EXECUTE FUNCTION set_updated_at();

-- New exercise fields. Existing exercises get weight_reps and other.
ALTER TABLE exercises
    ADD COLUMN tracking_type TEXT NOT NULL DEFAULT 'weight_reps',
    ADD COLUMN equipment TEXT NOT NULL DEFAULT 'other',
    ADD COLUMN creator_id UUID,
    ADD COLUMN instructions TEXT,
    ADD COLUMN image_url TEXT,
    ADD COLUMN video_url TEXT;
ALTER TABLE exercises
    ALTER COLUMN tracking_type DROP DEFAULT,
    ALTER COLUMN equipment DROP DEFAULT;

-- Stable order for paginated lists of exercises.
CREATE INDEX exercises_name_id_idx ON exercises (name, id) WHERE deleted_at IS NULL;
