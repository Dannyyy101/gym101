-- Food a user tracked (decision 0046): private to its creator, synced in the creator's user scope.

CREATE TABLE food_entries (
    id UUID PRIMARY KEY,
    creator_id UUID NOT NULL REFERENCES users (id),
    -- The tracked food. No foreign key: foods are reference data that may be refreshed; the entry
    -- keeps the id and a copy of the values.
    food_id UUID NOT NULL,
    name TEXT NOT NULL,
    amount_grams DOUBLE PRECISION NOT NULL CHECK (amount_grams > 0),
    eaten_at TIMESTAMPTZ NOT NULL,
    -- Totals for the tracked amount, not per 100 g.
    energy_kcal DOUBLE PRECISION NOT NULL CHECK (energy_kcal >= 0),
    fat DOUBLE PRECISION NOT NULL CHECK (fat >= 0),
    carbohydrates DOUBLE PRECISION NOT NULL CHECK (carbohydrates >= 0),
    protein DOUBLE PRECISION NOT NULL CHECK (protein >= 0),
    saturated_fat DOUBLE PRECISION CHECK (saturated_fat >= 0),
    sugars DOUBLE PRECISION CHECK (sugars >= 0),
    fiber DOUBLE PRECISION CHECK (fiber >= 0),
    salt DOUBLE PRECISION CHECK (salt >= 0),
    version BIGINT NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE TRIGGER food_entries_set_updated_at BEFORE UPDATE ON food_entries
    FOR EACH ROW EXECUTE FUNCTION set_updated_at();

-- Stable order for the entries of one user in a time range.
CREATE INDEX food_entries_creator_eaten_at_id_idx ON food_entries (creator_id, eaten_at, id);
