-- Sets of exercises tracked per side (decision 0035): every side is its own set row. Empty for
-- sets that count for both sides at once.

ALTER TABLE workout_template_sets ADD COLUMN side TEXT CHECK (side IN ('left', 'right'));

ALTER TABLE workout_sets ADD COLUMN side TEXT CHECK (side IN ('left', 'right'));
