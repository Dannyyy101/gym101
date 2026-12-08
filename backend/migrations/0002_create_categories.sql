CREATE TABLE categories (
    id UUID PRIMARY KEY,
    name TEXT NOT NULL,
    version BIGINT NOT NULL DEFAULT nextval('change_version_seq'),
    deleted_at TIMESTAMPTZ
);

INSERT INTO categories (id, name) VALUES ('544e6387-d4e0-4f1d-ad8b-f747cfab85ad', 'Strength training');

-- Replace the text column exercises.category with a reference to categories.
ALTER TABLE exercises ADD COLUMN category_id UUID REFERENCES categories (id);
UPDATE exercises SET category_id = '544e6387-d4e0-4f1d-ad8b-f747cfab85ad' WHERE category = 'strength';
ALTER TABLE exercises ALTER COLUMN category_id SET NOT NULL;
ALTER TABLE exercises DROP COLUMN category;
