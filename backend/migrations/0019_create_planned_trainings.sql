-- Planned trainings and invitations to them (decision 0063).

CREATE TABLE planned_trainings (
    id UUID PRIMARY KEY,
    creator_id UUID NOT NULL REFERENCES users (id),
    -- No foreign key: the template may be deleted at any time; the plan keeps the id.
    template_id UUID NOT NULL,
    -- The day of the training, for a repeating training the day the series starts.
    date DATE NOT NULL,
    -- The repeat rule; NULL for a training that happens once.
    recurrence JSONB,
    -- Single occurrences of a series that were changed or removed.
    exceptions JSONB NOT NULL,
    -- The series this one continues after "all future trainings" were changed. No foreign key:
    -- the earlier series may be deleted later.
    continues_id UUID,
    version BIGINT NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE TRIGGER planned_trainings_set_updated_at BEFORE UPDATE ON planned_trainings
    FOR EACH ROW EXECUTE FUNCTION set_updated_at();
CREATE INDEX planned_trainings_creator_idx ON planned_trainings (creator_id);

-- A friend invited to a planned training, for a series to all of its occurrences.
CREATE TABLE planned_training_invitations (
    planned_training_id UUID NOT NULL REFERENCES planned_trainings (id) ON DELETE CASCADE,
    user_id UUID NOT NULL REFERENCES users (id),
    status TEXT NOT NULL DEFAULT 'pending' CHECK (status IN ('pending', 'accepted', 'declined')),
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    PRIMARY KEY (planned_training_id, user_id)
);
CREATE TRIGGER planned_training_invitations_set_updated_at BEFORE UPDATE ON planned_training_invitations
    FOR EACH ROW EXECUTE FUNCTION set_updated_at();
CREATE INDEX planned_training_invitations_user_idx ON planned_training_invitations (user_id, planned_training_id);
