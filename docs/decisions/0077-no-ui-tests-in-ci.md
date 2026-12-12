# 0077: No UI tests in CI

- Date: 2026-12-12
- Status: Accepted

## Context

The job `iOS UI tests` (decision 0071) ran on every pull request. The owner does not want it in the pipeline.

## Decision

The job is removed from `.github/workflows/ci.yaml` and from the required checks (decision 0075). The tests and `ios/scripts/run-ui-tests.sh` stay and are run locally.

## Consequences

- CI no longer notices a broken UI flow. `iOS` still only builds the app.
- Pull requests no longer wait for the UI tests.
- The repository secrets `UI_TEST_EMAIL` and `UI_TEST_PASSWORD` are no longer used by any workflow.
