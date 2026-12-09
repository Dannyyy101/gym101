-- The size of one serving in grams (decision 0047), from the export's `serving_quantity`. Empty if
-- the product has none or the value is not usable.

ALTER TABLE foods ADD COLUMN serving_grams DOUBLE PRECISION CHECK (serving_grams > 0);
