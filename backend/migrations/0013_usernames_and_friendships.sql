-- Usernames and friendships (decision 0042).

-- The name other users find a user by. Empty until the user picks one; set once.
ALTER TABLE users ADD COLUMN username TEXT UNIQUE CHECK (username ~ '^[a-z0-9_]{3,20}$');

-- A friend request (`pending`) that becomes a friendship (`accepted`). One row per pair of
-- users, whoever sent the request.
CREATE TABLE friendships (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    requester_id UUID NOT NULL REFERENCES users (id),
    addressee_id UUID NOT NULL REFERENCES users (id),
    status TEXT NOT NULL DEFAULT 'pending' CHECK (status IN ('pending', 'accepted')),
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    CHECK (requester_id <> addressee_id)
);
CREATE TRIGGER friendships_set_updated_at BEFORE UPDATE ON friendships
    FOR EACH ROW EXECUTE FUNCTION set_updated_at();

-- At most one request or friendship per pair, in either direction.
CREATE UNIQUE INDEX friendships_pair_idx ON friendships (LEAST(requester_id, addressee_id), GREATEST(requester_id, addressee_id));
-- Lists of a user's incoming and outgoing requests and friendships.
CREATE INDEX friendships_requester_idx ON friendships (requester_id);
CREATE INDEX friendships_addressee_idx ON friendships (addressee_id);
