-- Runs, rides and swims are workouts with an endurance part (decision 0082). A workout has
-- either exercises or an endurance part; strength workouts leave these columns empty.

ALTER TABLE workouts
    ADD COLUMN endurance_sport TEXT,
    ADD COLUMN endurance_location TEXT,
    -- The time the workout ran, without pauses.
    ADD COLUMN endurance_duration_seconds INTEGER CHECK (endurance_duration_seconds >= 0),
    ADD COLUMN endurance_distance_meters DOUBLE PRECISION CHECK (endurance_distance_meters >= 0),
    ADD CONSTRAINT workouts_endurance_complete CHECK (
        (endurance_sport IS NULL) = (endurance_duration_seconds IS NULL)
        AND (endurance_sport IS NOT NULL OR (endurance_location IS NULL AND endurance_distance_meters IS NULL))
    );
