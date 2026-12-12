-- One-off (decision 0078): imports the exercises of Labs-101 into the shared exercise library. Exercises
-- whose name already exists (ignoring case) are left untouched, so running it again adds nothing.
-- `creator` is the users.id that becomes the creator, the only user who may delete them, e.g.:
--
-- Run it only against a backend that knows the body part neck (decision 0079); an older one can no
-- longer read the exercises.
--
--   kubectl -n gym101 exec -i gym101-postgres-0 -- \
--     psql -U gym101 -d gym101 -v creator=<users.id> < scripts/import-labs-101-exercises.sql

\set ON_ERROR_STOP on

BEGIN;

-- The lock of the shared scope, as the backend takes it (sync/transaction.rs), so that no client
-- skips one of the new versions.
SELECT pg_advisory_xact_lock(hashtextextended('shared', 7101001));

-- Stops the import if the creator is not a user: the division fails.
SELECT 1 / count(*) AS creator_exists FROM users WHERE id = :'creator';

INSERT INTO categories (id, name)
VALUES ('6d1f0a52-3c5e-4f0b-9a7d-2b8e4c1a9f01', 'Running'),
       ('6d1f0a52-3c5e-4f0b-9a7d-2b8e4c1a9f02', 'Swimming'),
       ('6d1f0a52-3c5e-4f0b-9a7d-2b8e4c1a9f03', 'Stretching'),
       ('6d1f0a52-3c5e-4f0b-9a7d-2b8e4c1a9f04', 'Cardio')
ON CONFLICT (id) DO NOTHING;

-- body_parts are ordered from the most to the least worked one.
CREATE TEMPORARY TABLE import (
    name TEXT NOT NULL,
    category TEXT NOT NULL,
    tracking_type TEXT NOT NULL,
    equipment TEXT NOT NULL,
    unilateral BOOLEAN NOT NULL,
    body_parts TEXT[] NOT NULL,
    description TEXT
) ON COMMIT DROP;

INSERT INTO import (name, category, tracking_type, equipment, unilateral, body_parts, description) VALUES
('Butterfly', 'Strength training', 'weight_reps', 'machine', false, '{chest,shoulders}', NULL),
('Schrägbankdrücken', 'Strength training', 'weight_reps', 'barbell', false, '{chest,shoulders,triceps}', 'Langhantel auf der Schrägbank (30–45°), betont die obere Brust'),
('Kurzhantel-Bankdrücken', 'Strength training', 'weight_reps', 'dumbbell', false, '{chest,triceps,shoulders}', 'Flachbank mit Kurzhanteln, größerer Bewegungsumfang als mit der Langhantel'),
('Kabelzug-Crossover', 'Strength training', 'weight_reps', 'cable', false, '{chest,shoulders}', 'Kabel von oben vor dem Körper zusammenführen'),
('Dips', 'Strength training', 'reps', 'bodyweight', false, '{triceps,chest,shoulders}', 'Am Barren, Oberkörper leicht nach vorne für mehr Brust, aufrecht für mehr Trizeps'),
('Liegestütze', 'Strength training', 'reps', 'bodyweight', false, '{chest,triceps,shoulders,abs}', 'Körper gerade halten, Brust bis kurz über den Boden'),
('Klimmzüge', 'Strength training', 'reps', 'bodyweight', false, '{lats,upper_back,biceps,forearms}', 'Obergriff, schulterbreit, Kinn über die Stange'),
('Langhantelrudern', 'Strength training', 'weight_reps', 'barbell', false, '{upper_back,lats,traps,lower_back,biceps}', 'Oberkörper vorgebeugt, Stange zum Bauchnabel ziehen'),
('Kurzhantelrudern einarmig', 'Strength training', 'weight_reps', 'dumbbell', true, '{lats,upper_back,biceps}', 'Auf der Bank abgestützt, Hantel zur Hüfte ziehen'),
('Kreuzheben', 'Strength training', 'weight_reps', 'barbell', false, '{lower_back,glutes,hamstrings,traps,quadriceps,forearms}', 'Langhantel vom Boden, Rücken neutral, Hüfte und Knie gleichzeitig strecken'),
('Hyperextensions', 'Strength training', 'reps', 'bodyweight', false, '{lower_back,glutes,hamstrings}', 'Rückenstrecker an der Hyperextension-Bank'),
('Face Pulls', 'Strength training', 'weight_reps', 'cable', false, '{shoulders,traps,upper_back}', 'Seil am Kabel auf Gesichtshöhe ziehen, Ellbogen hoch'),
('Schulterdrücken', 'Strength training', 'weight_reps', 'barbell', false, '{shoulders,triceps,traps}', 'Stehend oder sitzend mit Lang- oder Kurzhanteln über Kopf drücken'),
('Seitheben', 'Strength training', 'weight_reps', 'dumbbell', false, '{shoulders,traps}', 'Kurzhanteln seitlich bis Schulterhöhe heben'),
('Reverse Flys', 'Strength training', 'weight_reps', 'dumbbell', false, '{shoulders,upper_back}', 'Vorgebeugt oder an der Maschine, hintere Schulter'),
('Shrugs', 'Strength training', 'weight_reps', 'dumbbell', false, '{traps,forearms}', 'Schultern mit schweren Hanteln Richtung Ohren ziehen'),
('Langhantel-Curls', 'Strength training', 'weight_reps', 'barbell', false, '{biceps,forearms}', 'Stehend, Ellbogen am Körper'),
('Hammer Curls', 'Strength training', 'weight_reps', 'dumbbell', false, '{biceps,forearms}', 'Kurzhanteln im neutralen Griff curlen'),
('Trizepsdrücken am Kabel', 'Strength training', 'weight_reps', 'cable', false, '{triceps}', 'Seil oder Stange nach unten drücken, Ellbogen fixiert'),
('French Press', 'Strength training', 'weight_reps', 'barbell', false, '{triceps}', 'SZ-Stange liegend zur Stirn absenken'),
('Unterarmcurls', 'Strength training', 'weight_reps', 'barbell', false, '{forearms}', 'Unterarme auf der Bank, Handgelenke beugen'),
('Kniebeugen', 'Strength training', 'weight_reps', 'barbell', false, '{quadriceps,glutes,hamstrings,adductors,lower_back}', 'Langhantel auf dem oberen Rücken, mindestens bis parallel'),
('Frontkniebeugen', 'Strength training', 'weight_reps', 'barbell', false, '{quadriceps,glutes,abs}', 'Langhantel vorne auf den Schultern, Oberkörper aufrecht'),
('Beinpresse', 'Strength training', 'weight_reps', 'machine', false, '{quadriceps,glutes,hamstrings}', 'Füße schulterbreit, Knie nicht ganz durchstrecken'),
('Ausfallschritte', 'Strength training', 'weight_reps', 'dumbbell', true, '{quadriceps,glutes,hamstrings,adductors}', 'Mit Kurzhanteln, abwechselnd oder gehend'),
('Bulgarian Split Squats', 'Strength training', 'weight_reps', 'dumbbell', true, '{quadriceps,glutes,adductors}', 'Hinterer Fuß auf der Bank, einbeinige Kniebeuge'),
('Rumänisches Kreuzheben', 'Strength training', 'weight_reps', 'barbell', false, '{hamstrings,glutes,lower_back}', 'Knie leicht gebeugt, Hüfte nach hinten schieben, Dehnung im Beinbeuger'),
('Beinstrecker', 'Strength training', 'weight_reps', 'machine', false, '{quadriceps}', 'Maschine, Quadrizeps isoliert'),
('Beinbeuger liegend', 'Strength training', 'weight_reps', 'machine', false, '{hamstrings,calves}', 'Maschine, Fersen Richtung Gesäß'),
('Hip Thrusts', 'Strength training', 'weight_reps', 'barbell', false, '{glutes,hamstrings}', 'Oberer Rücken auf der Bank, Langhantel auf der Hüfte, Hüfte strecken'),
('Wadenheben stehend', 'Strength training', 'weight_reps', 'machine', false, '{calves}', 'Auf der Kante stehend, volle Dehnung und auf die Zehenspitzen'),
('Adduktorenmaschine', 'Strength training', 'weight_reps', 'machine', false, '{adductors}', 'Beine gegen den Widerstand zusammendrücken'),
('Plank', 'Strength training', 'time', 'bodyweight', false, '{abs,obliques,lower_back}', 'Unterarmstütz, Körper gerade, auf Zeit'),
('Seitstütz', 'Strength training', 'time', 'bodyweight', true, '{obliques,abs}', 'Seitlicher Unterarmstütz, auf Zeit'),
('Crunches', 'Strength training', 'reps', 'bodyweight', false, '{abs}', 'Oberkörper einrollen, unterer Rücken bleibt am Boden'),
('Beinheben hängend', 'Strength training', 'reps', 'bodyweight', false, '{abs,obliques,forearms}', 'An der Stange hängend Beine bzw. Knie anheben'),
('Russian Twists', 'Strength training', 'reps', 'bodyweight', false, '{obliques,abs}', 'Sitzend, Oberkörper zurückgelehnt, abwechselnd zur Seite drehen'),
('Lockerer Dauerlauf', 'Running', 'distance', 'other', false, '{calves,quadriceps,hamstrings,glutes}', 'Ruhiges Tempo in Zone 2'),
('Intervalllauf', 'Running', 'distance', 'other', false, '{quadriceps,calves,hamstrings,glutes}', 'Schnelle Abschnitte mit Trabpausen, z. B. 6 × 800 m'),
('Tempodauerlauf', 'Running', 'time', 'other', false, '{quadriceps,calves,hamstrings,glutes}', '20–40 min an der Schwelle'),
('Kraulschwimmen', 'Swimming', 'distance', 'other', false, '{lats,shoulders,upper_back,triceps,abs}', 'Freistil'),
('Brustschwimmen', 'Swimming', 'distance', 'other', false, '{chest,adductors,upper_back,quadriceps}', 'Brustbeinschlag mit Armzug'),
('Oberschenkel-Dehnung', 'Stretching', 'time', 'bodyweight', true, '{quadriceps}', 'Stehend, Ferse zum Gesäß ziehen'),
('Beinbeuger-Dehnung', 'Stretching', 'time', 'bodyweight', true, '{hamstrings}', 'Bein gestreckt auflegen, Oberkörper nach vorne'),
('Brust-Dehnung', 'Stretching', 'time', 'bodyweight', true, '{chest,shoulders}', 'Unterarm am Türrahmen, Oberkörper wegdrehen'),
('Waden-Dehnung', 'Stretching', 'time', 'bodyweight', true, '{calves}', 'An der Wand, hinteres Bein gestreckt, Ferse am Boden'),
('Kurzhantel Schrägbankdrücken', 'Strength training', 'weight_reps', 'dumbbell', false, '{chest,shoulders}', NULL),
('Decline Crunch', 'Strength training', 'reps', 'bodyweight', false, '{abs}', NULL),
('Glute-Bridges', 'Strength training', 'reps', 'bodyweight', false, '{glutes}', NULL),
('Abduktoren', 'Strength training', 'weight_reps', 'machine', false, '{abductors,glutes}', NULL),
('Crosstrainer', 'Cardio', 'time', 'machine', false, '{quadriceps,glutes,hamstrings,calves}', 'Ganzkörper-Ausdauer am Crosstrainer'),
('Stepper', 'Cardio', 'time', 'machine', false, '{quadriceps,glutes,calves,hamstrings}', 'Treppensteigen an der Maschine'),
('Seilspringen', 'Cardio', 'time', 'other', false, '{calves,quadriceps,shoulders,forearms}', 'Springseil, locker oder in Intervallen'),
('Rudergerät', 'Cardio', 'distance', 'machine', false, '{lats,quadriceps,upper_back,glutes,hamstrings,biceps}', 'Rudern an der Maschine'),
('Fahrradergometer', 'Cardio', 'time', 'machine', false, '{quadriceps,glutes,hamstrings,calves}', 'Radfahren auf dem Ergometer'),
('Laufband', 'Cardio', 'time', 'machine', false, '{quadriceps,calves,hamstrings,glutes}', 'Laufen oder Gehen auf dem Laufband'),
('Brustpresse (Maschine)', 'Strength training', 'weight_reps', 'machine', false, '{chest,shoulders,triceps}', NULL),
('Wall Slides', 'Stretching', 'reps', 'bodyweight', false, '{shoulders,upper_back,traps}', NULL),
('Handstand', 'Strength training', 'time', 'bodyweight', false, '{shoulders,abs,traps,quadriceps,triceps}', 'Schweizer Handstände an der Wand'),
('Band Pull-Aparts', 'Stretching', 'reps', 'band', false, '{upper_back,shoulders,traps}', NULL),
('Chin Tucks (Kinn nach hinten schieben)', 'Stretching', 'reps', 'bodyweight', false, '{neck}', NULL),
('Nacken-Seitdehnung', 'Stretching', 'time', 'bodyweight', true, '{neck,traps}', NULL),
('BWS-Rotation (Open Book)', 'Stretching', 'reps', 'bodyweight', true, '{upper_back,obliques}', NULL),
('Brust-Dehnung im Türrahmen', 'Stretching', 'time', 'bodyweight', false, '{chest,shoulders}', NULL),
('Katze-Kuh', 'Stretching', 'reps', 'bodyweight', false, '{lower_back,upper_back,abs}', NULL),
('Hüftbeuger-Dehnung', 'Stretching', 'time', 'bodyweight', true, '{quadriceps}', NULL),
('Kind-Pose', 'Stretching', 'time', 'bodyweight', false, '{lower_back,lats,glutes}', NULL),
('Lat Pullover', 'Strength training', 'weight_reps', 'cable', false, '{lats,chest,triceps}', NULL);

DELETE FROM import
WHERE lower(name) IN (SELECT lower(name) FROM exercises);

-- Every new exercise with its body parts and its entry in the change log of the sync. The most
-- worked body part gets intensity 5, the second 3, all others 2.
WITH new_exercises AS (
    INSERT INTO exercises (id, creator_id, name, description, category_id, tracking_type, equipment, unilateral)
    SELECT gen_random_uuid(), :'creator', import.name, import.description, categories.id,
           import.tracking_type, import.equipment, import.unilateral
    FROM import
    JOIN categories ON categories.name = import.category AND categories.deleted_at IS NULL
    RETURNING id, name, version
), new_body_parts AS (
    INSERT INTO exercise_body_parts (exercise_id, body_part, intensity)
    SELECT new_exercises.id, load.body_part, CASE load.rank WHEN 1 THEN 5 WHEN 2 THEN 3 ELSE 2 END
    FROM new_exercises
    JOIN import USING (name)
    CROSS JOIN LATERAL unnest(import.body_parts) WITH ORDINALITY AS load (body_part, rank)
)
INSERT INTO sync_changes (scope, entity_type, entity_id, version, deleted)
SELECT 'shared', 'exercise', id, version, false
FROM new_exercises;

COMMIT;
