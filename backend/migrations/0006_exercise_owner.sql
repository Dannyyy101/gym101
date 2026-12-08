-- Every synced record belongs to a user (decision 0021). Nullable for now: existing exercises
-- get their owner from scripts/assign-unowned-exercises.sql before migration 0007.
ALTER TABLE exercises ADD COLUMN user_id UUID REFERENCES users (id);
