-- Server-assigned change version shared by all synced records.
CREATE SEQUENCE change_version_seq;

CREATE TABLE exercises (
    id UUID PRIMARY KEY,
    name TEXT NOT NULL,
    description TEXT,
    category TEXT NOT NULL,
    unilateral BOOLEAN NOT NULL,
    version BIGINT NOT NULL DEFAULT nextval('change_version_seq'),
    deleted_at TIMESTAMPTZ
);

CREATE TABLE exercise_body_parts (
    exercise_id UUID NOT NULL REFERENCES exercises (id),
    body_part TEXT NOT NULL,
    intensity SMALLINT NOT NULL CHECK (intensity BETWEEN 1 AND 5),
    PRIMARY KEY (exercise_id, body_part)
);
