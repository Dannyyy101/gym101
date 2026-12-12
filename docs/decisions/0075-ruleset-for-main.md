# 0075: Ruleset for main

- Date: 2026-12-12
- Status: Accepted

## Context

Every feature goes through a branch and a pull request (decision 0070), and CI runs on every pull request (decision 0037). Nothing on GitHub enforced either.

## Decision

Two repository rulesets protect the default branch:

- `main`: changes need a pull request. No approval is required, because nobody can approve their own pull request.
- `main`: the CI jobs `Backend` and `iOS` must pass. The branch does not have to be up to date with `main`.
- `main`: repository admins can always bypass it, so the owner can push directly.
- `main-history`: force pushes and deleting the branch are blocked. Nobody can bypass it.

The rulesets live in the GitHub repository settings.

## Consequences

- Only admins can commit directly to `main`. CI does not run for such commits.
- A pull request can't be merged while a required job fails or is still running, except by an admin.
- Rule 7 in `CLAUDE.md` (decision 0070) is no longer enforced for admins.
- Renaming a CI job requires updating the ruleset, otherwise pull requests wait for a check that never reports.
- Two pull requests that pass on their own can still break `main` together.
