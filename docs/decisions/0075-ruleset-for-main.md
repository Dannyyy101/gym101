# 0075: Ruleset for main

- Date: 2026-12-12
- Status: Accepted

## Context

Every feature goes through a branch and a pull request (decision 0070), and CI runs on every pull request (decision 0037). Nothing on GitHub enforced either.

## Decision

A repository ruleset named `main` protects the default branch:

- Changes need a pull request. No approval is required, because nobody can approve their own pull request.
- The CI jobs `Backend`, `iOS`, and `iOS UI tests` must pass. The branch does not have to be up to date with `main`.
- Force pushes and deleting the branch are blocked.
- Nobody can bypass the ruleset.

The ruleset lives in the GitHub repository settings.

## Consequences

- Nothing can be committed directly to `main`.
- A pull request can't be merged while a required job fails or is still running.
- Renaming a CI job requires updating the ruleset, otherwise pull requests wait for a check that never reports.
- Pull requests from forks skip `iOS UI tests`, and GitHub counts a skipped job as passed.
- Two pull requests that pass on their own can still break `main` together.
