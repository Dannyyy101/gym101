# 0076: Only the owner changes the CI/CD pipeline

- Date: 2026-12-12
- Status: Accepted

## Context

The workflows in `.github/` decide what has to pass before a merge and what gets deployed. Only `Dannyyy101` may change them.

## Decision

`.github/CODEOWNERS` makes `Dannyyy101` the owner of `.github/`. A second ruleset named `ci-cd-owner` requires a code owner review on the default branch. Repository admins can bypass it on a pull request, because nobody can approve their own. It is separate from the ruleset `main` (decision 0075), so this bypass does not skip the CI checks.

## Consequences

- A change to `.github/` by anyone else can't be merged without the owner's approval.
- The owner merges their own pipeline changes by bypassing the rule.
- Anyone who gets the admin role can bypass it too.
- Tools that act with the owner's account, such as coding agents, count as the owner.
- Files outside `.github/` that the pipeline runs, such as `ios/scripts/run-ui-tests.sh` and `backend/Dockerfile`, are not protected.
- The rule limits merging, not running: someone with write access can still run a changed workflow from their own branch, with access to the repository secrets.
