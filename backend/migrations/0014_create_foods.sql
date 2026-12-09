-- Foods from the Open Food Facts export (decision 0045). Shared reference data, filled by the
-- `import_foods` binary, not part of the sync core. All nutrient amounts are per 100 g.

CREATE EXTENSION IF NOT EXISTS pg_trgm;

CREATE TABLE foods (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    barcode TEXT NOT NULL UNIQUE,
    name TEXT NOT NULL,
    brand TEXT,
    quantity TEXT,
    image_url TEXT,
    image_small_url TEXT,
    energy_kcal DOUBLE PRECISION NOT NULL,
    fat DOUBLE PRECISION NOT NULL,
    carbohydrates DOUBLE PRECISION NOT NULL,
    protein DOUBLE PRECISION NOT NULL,
    saturated_fat DOUBLE PRECISION,
    sugars DOUBLE PRECISION,
    fiber DOUBLE PRECISION,
    salt DOUBLE PRECISION,
    -- Every further `*_100g` value of the export (vitamins, minerals, ...), by nutrient name.
    nutrients JSONB NOT NULL DEFAULT '{}',
    -- What food search matches against: lower-case name and brand.
    search_text TEXT GENERATED ALWAYS AS (lower(name || ' ' || coalesce(brand, ''))) STORED,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE TRIGGER foods_set_updated_at BEFORE UPDATE ON foods
    FOR EACH ROW EXECUTE FUNCTION set_updated_at();

-- Substring, prefix and typo-tolerant search on name and brand.
CREATE INDEX foods_search_text_idx ON foods USING GIN (search_text gin_trgm_ops);
