-- One-off, between migrations 0006 and 0007 (decision 0021): gives every exercise without an owner
-- to one user, who also becomes its creator. Run it once that user has signed in, e.g.:
--
--   docker exec -i backend-db-1 psql -U gym101 -d gym101 -v owner=<users.id> < scripts/assign-unowned-exercises.sql
--
-- Migration 0007 refuses to run while exercises without an owner exist.
UPDATE exercises
SET user_id = :'owner', creator_id = :'owner'
WHERE user_id IS NULL;
