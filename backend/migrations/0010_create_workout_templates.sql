-- Workout templates (decision 0026): private to their creator, synced in the creator's user scope.

CREATE TABLE workout_templates (
    id UUID PRIMARY KEY,
    creator_id UUID NOT NULL REFERENCES users (id),
    name TEXT NOT NULL,
    version BIGINT NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE TRIGGER workout_templates_set_updated_at BEFORE UPDATE ON workout_templates
    FOR EACH ROW EXECUTE FUNCTION set_updated_at();

-- Stable order for paginated lists of one user's templates.
CREATE INDEX workout_templates_creator_name_id_idx ON workout_templates (creator_id, name, id);

-- The exercises of a template, in order. No foreign key to exercises: exercises are shared and
-- their creator may delete them at any time; the template keeps the id.
CREATE TABLE workout_template_exercises (
    template_id UUID NOT NULL REFERENCES workout_templates (id) ON DELETE CASCADE,
    position INTEGER NOT NULL,
    exercise_id UUID NOT NULL,
    PRIMARY KEY (template_id, position)
);

-- The target values of each set of a template exercise, in order. Which values are set depends
-- on the exercise's tracking type.
CREATE TABLE workout_template_sets (
    template_id UUID NOT NULL,
    exercise_position INTEGER NOT NULL,
    position INTEGER NOT NULL,
    reps INTEGER CHECK (reps >= 0),
    weight_kg DOUBLE PRECISION CHECK (weight_kg >= 0),
    duration_seconds INTEGER CHECK (duration_seconds >= 0),
    distance_meters DOUBLE PRECISION CHECK (distance_meters >= 0),
    rest_seconds INTEGER CHECK (rest_seconds >= 0),
    PRIMARY KEY (template_id, exercise_position, position),
    FOREIGN KEY (template_id, exercise_position)
        REFERENCES workout_template_exercises (template_id, position) ON DELETE CASCADE
);
