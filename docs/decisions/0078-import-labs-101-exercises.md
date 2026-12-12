# 0078: Import the Labs-101 exercises with a one-off script

- **Date:** 2026-12-12
- **Status:** Accepted

## Context

Production holds only a few exercises. The exercise library of Labs-101 should be available there. It has names, categories, descriptions and body parts, but no tracking type, equipment, per-side flag or intensities.

## Decision

- **One-off SQL script** `backend/scripts/import-labs-101-exercises.sql`, run with `psql` in the production Postgres pod.
- **Categories** Running, Swimming, Stretching and Cardio are created by the script. This is an exception to [0007](0007-categories-table.md) (new categories come through migrations): they exist only where the script ran.
- **Names and descriptions stay German**, like the existing exercises. The note "Wdh = Sekunden" is dropped, because these exercises are tracked by time.
- **Existing names are skipped** (ignoring case). "Latziehen" and "Kabelrudern sitzend" are left out of the script, because they are the existing "Latzug" and "Rudern am Kabel".
- **Missing body parts** are filled in by hand, and lats are added to pulling exercises, which Labs-101 counted as upper back.
- **Intensities** follow the order of the body parts: 5, then 3, then 2 for all others.
- **Tracking type, equipment and per side** are chosen per exercise in the script.
- **Creator** is a user given when the script is run, who may therefore delete the exercises.

## Consequences

- The neck stretches and "Chin Tucks" use `neck` ([0079](0079-neck-body-part.md)), so the script may only run once the backend with it is deployed.
- Dev and local databases don't get the exercises or categories unless the script is run there too.
