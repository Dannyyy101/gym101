-- Likes and emoji reactions on workouts in the feed (decision 0051).

-- One like per user and workout.
CREATE TABLE workout_likes (
    workout_id UUID NOT NULL REFERENCES workouts (id) ON DELETE CASCADE,
    user_id UUID NOT NULL REFERENCES users (id),
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    PRIMARY KEY (workout_id, user_id)
);
CREATE TRIGGER workout_likes_set_updated_at BEFORE UPDATE ON workout_likes
    FOR EACH ROW EXECUTE FUNCTION set_updated_at();

-- At most one emoji reaction per user and workout; a new one replaces the old one.
CREATE TABLE workout_reactions (
    workout_id UUID NOT NULL REFERENCES workouts (id) ON DELETE CASCADE,
    user_id UUID NOT NULL REFERENCES users (id),
    emoji TEXT NOT NULL CHECK (octet_length(emoji) BETWEEN 1 AND 64),
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    PRIMARY KEY (workout_id, user_id)
);
CREATE TRIGGER workout_reactions_set_updated_at BEFORE UPDATE ON workout_reactions
    FOR EACH ROW EXECUTE FUNCTION set_updated_at();

-- Stable order of the feed: the workouts of the user and their friends, newest end first.
CREATE INDEX workouts_creator_ended_at_id_idx ON workouts (creator_id, ended_at DESC, id DESC);
