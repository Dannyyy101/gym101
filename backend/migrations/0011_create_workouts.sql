-- Finished workouts (decision 0031): private to their creator, synced in the creator's user scope.

CREATE TABLE workouts (
    id UUID PRIMARY KEY,
    creator_id UUID NOT NULL REFERENCES users (id),
    -- The template the workout was started from. No foreign key: the template may be deleted
    -- later; the workout keeps the id.
    template_id UUID,
    name TEXT NOT NULL,
    started_at TIMESTAMPTZ NOT NULL,
    ended_at TIMESTAMPTZ NOT NULL CHECK (ended_at >= started_at),
    version BIGINT NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE TRIGGER workouts_set_updated_at BEFORE UPDATE ON workouts
    FOR EACH ROW EXECUTE FUNCTION set_updated_at();

-- Stable order for paginated lists of one user's workouts, newest first.
CREATE INDEX workouts_creator_started_at_id_idx ON workouts (creator_id, started_at DESC, id DESC);

-- The exercises of a workout, in order. No foreign key to exercises: exercises are shared and
-- their creator may delete them at any time; the workout keeps the id.
CREATE TABLE workout_exercises (
    workout_id UUID NOT NULL REFERENCES workouts (id) ON DELETE CASCADE,
    position INTEGER NOT NULL,
    exercise_id UUID NOT NULL,
    PRIMARY KEY (workout_id, position)
);

-- The values of each completed set of a workout exercise, in order. Which values are set
-- depends on the exercise's tracking type.
CREATE TABLE workout_sets (
    workout_id UUID NOT NULL,
    exercise_position INTEGER NOT NULL,
    position INTEGER NOT NULL,
    reps INTEGER CHECK (reps >= 0),
    weight_kg DOUBLE PRECISION CHECK (weight_kg >= 0),
    duration_seconds INTEGER CHECK (duration_seconds >= 0),
    distance_meters DOUBLE PRECISION CHECK (distance_meters >= 0),
    PRIMARY KEY (workout_id, exercise_position, position),
    FOREIGN KEY (workout_id, exercise_position)
        REFERENCES workout_exercises (workout_id, position) ON DELETE CASCADE
);
